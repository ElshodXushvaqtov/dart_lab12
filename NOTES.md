# Lab 12 - People Book - Lab notes

## Part 1. Setup and first request

**1. Run peek.dart twice. Are the people the same? Then without seed.**

With `seed=lab12` I ran peek.dart 4 times and every time I got the same three people: Douglas, Ibralina and ایلیا. The info part also said `seed: lab12`.

Then I removed the seed and ran it two more times. The first run gave Milana, Maksymilian and کیانا, the second gave Aiden, Badreddine and Adam. The seed in info was different every time (`ac4de320069e3637` and `091249efaf2d1467`).

So the seed makes the result repeatable. This is important for paging, because page 2 only continues page 1 if both use the same seed. Without a seed every request is just a new random list. For tests it matters too, because the data has to stay the same every time the test runs.

**2. Nested object, number sent as a string, unique id**

- Nested two levels deep: `location.coordinates` (has latitude and longitude). `location.street` and `location.timezone` are also two levels deep.
- Number sent as a string: `location.coordinates.latitude`. In my fixture it is `"87.3217"` and longitude is `"-113.9607"`. `timezone.offset` is also a string (`"+10:00"`).
- Unique id: `login.uuid`, for example `42f5dc11-3943-49d6-8f79-581949b5c22f`.

**3. results=20 with nat=us,gb,nl, type of every postcode**

I got 20 people: 5 from US, 10 from GB and 5 from NL. All US postcodes were `int`. All GB and NL postcodes were `String`, because they have letters and spaces in them.

So one key can come as two different types depending on the country. `as String` would crash on US people and `as int` would crash on GB and NL people. That's why in the model I used `location['postcode'].toString()`, it works for both.

**4. gender=female together with a seed**

The filter was not respected. I asked for 10 people and got 6 female and 4 male (Douglas, ایلیا, Kenan, Giorgio). Also the first three were the same people as in the normal seeded request (Douglas, Ibralina, ایلیا). So when there is a seed, the API ignores gender and the seed decides who comes back. If I really needed only women I would have to drop the seed or filter the list in the app.

**5. info has no total. What does it mean for Load more?**

We don't know how many pages there are, so we can't show something like "page 2 of 10". The generator never runs out of people, so the Load more button can always be shown. To load the next page we only need to remember the seed and the current page number.

## Part 2. Models and API

**1. latitude comes as "-69.8246". What happens with `as double`?**

It crashes with a TypeError, because the value is a String and not a double (in my fixture it's `"87.3217"`, also a string). The right way is `double.parse(value.toString())`. With toString() it also works if one day the API sends a real number.

**2. Why ignore the keys we don't need, like login.password?**

The less we read, the less can break if the API changes something. The objects are also smaller. And we shouldn't keep passwords and hashes in the app or in the database if we never use them. With `inc=` we don't even download most of them.

## Part 3. Cubit

**1. Retry keeps the seed, refresh changes it. Why?**

Retry is used when the request failed, so the user just wants the same thing again and should see the same list. Pull to refresh means the user wants something new, so a new seed gives new people. The new seed is saved, so the new list is still there after a restart.

**2. Why did Lab 11 need a second request for details and this lab not?**

randomuser.me already sends the whole person in the list, and there is no endpoint to get one person by id. In Lab 11 the list only had short info and the full object came from a separate endpoint by id.

## Part 4. shared_preferences

**1. Belongs in shared_preferences or not**

| Item | Belongs? | Reason |
|---|---|---|
| Theme | Yes | It's just one small bool that we read at startup |
| Login token | No | shared_preferences is plain text and not encrypted, a token should go to secure storage |
| 500 favourite people | No | This is a lot of structured data that we want to sort, search and count, so SQLite is better. Prefs load everything into memory and have no queries |
| Last seed | Yes | One small string that we need to get the same list again |

**2. Misspell the key in one getter**

The compiler doesn't say anything, because a key is just a string. The getter reads a key that was never written, gets null and returns the default value. For the user it looks like the setting is not saved, for example page size goes back to 20 after restart.

**3. Device Explorer: where are the values stored?**

Key names: every key gets a flutter. prefix, so dark_mode becomes flutter.dark_mode.
Types: each value is stored with its type. The int page size shows up as long.
The string list: Android has no list type here, so the list is stored as one string with a long encoded prefix in front. The exact prefix depends on the package version.
Missing keys: a key only appears after it has been written. If you never touched dark mode, there's no flutter.dark_mode line.

**4. Uninstall and install again. What happened to the settings?**

The settings are gone and the defaults are back: light theme, 20 per page, all nationalities, and a new seed so the people are different. Uninstalling deletes the app's data folder, including this XML file and the SQLite database, so the favourites are gone too.

## Part 5. SQLite

**Birthday column type (T16)**

I stored birthday as `TEXT` in ISO-8601 format (like `1990-01-15T10:00:00.000Z`). SQLite doesn't have a DateTime type. ISO text is easy to read in App Inspection and it also sorts in the right order. Latitude and longitude are `REAL` and id_value is `TEXT` that can be null.

**1. search with the text put directly into the SQL, searching O'Brien**

The SQL becomes `... LIKE '%O'Brien%'`, so the `'` in the name closes the string too early and SQLite gives a syntax error. Someone could also type something that changes the query (SQL injection). With whereArgs the value is sent separately from the SQL, so SQLite treats it only as data, no matter what characters are inside.

**2. After T16 the app fails with "no such column". Why, and how to fix?**

onCreate only runs if the database file doesn't exist yet. The phone already had the old file and the version was still the same, so the old table without the new columns was used.

Two ways to fix it:
1. Uninstall the app or clear its data, then the file is created again. But all saved data is lost, so this is not ok for real users.
2. Increase the version and add the columns in onUpgrade with `ALTER TABLE ... ADD COLUMN`. The old rows stay. This is the right way for a real app.

**3. Why store the whole person and not only the uuid?**

The API can't give us a person by uuid and it doesn't save anything. So if we only had the uuid we could never show that person again. Also the favourites screen has to work without internet.

**4. App Inspection: SELECT nat, COUNT(*) FROM favourites GROUP BY nat**

nat	COUNT(*)
GB	2
US	1
FR	1

## Checkpoint questions

**1. Trace one person from the HTTP response to a favourites row and back after restart with no network**

- The response body is a `String`, in `_get` in `lib/data/people_api.dart`.
- `jsonDecode` turns it into a `Map<String, dynamic>`, also in `people_api.dart`.
- `PeoplePage.fromJson` (`lib/models/people_page.dart`) calls `Person.fromJson` (`lib/models/person.dart`) and I get a `Person`.
- The Cubit puts the list into the `PeopleLoaded` state (`lib/cubit/people_cubit.dart`) and `PersonTile` shows it.
- When I tap the star, `FavouritesCubit.toggle` (`lib/cubit/favourites_cubit.dart`) calls `FavouritesDb.add` (`lib/data/favourites_db.dart`). `person.toMap()` makes a `Map<String, Object?>` and it is saved as a row in the `favourites` table.
- After a restart without internet, `main.dart` opens the database, `FavouritesCubit.load` calls `FavouritesDb.all()`, which returns the rows as `List<Map<String, Object?>>`. `Person.fromMap` turns each row back into a `Person`, they go into the `FavouritesLoaded` state, and `lib/screens/favourites_screen.dart` shows them.

**2. Network, shared_preferences and SQLite**

- Network: new random people. We don't save them in prefs or SQLite because we want new people when we ask, not thousands of saved ones.
- shared_preferences: theme, page size, nationalities and seed. Not on the network because the API is read-only. Not in SQLite because a few simple settings don't need a table.
- SQLite: favourites. Not on the network because the API can't save or find a person by id. Not in prefs because we need to sort, search and count them, and prefs can't do queries.

**3. What do seed and page do together, and why save the seed?**

The seed decides which list is generated and page decides which part of that list we get. Together page 2 always continues page 1. The app saves the seed so after a restart the user sees the same people and Load more continues the same list.

**4. When do onCreate and onUpgrade run? What does the user lose with a reinstall?**

onCreate runs only once, when the database file doesn't exist. onUpgrade runs when the file exists but its version is lower than the version in the code. If the fix is to reinstall, the file is deleted and the user loses all favourites and notes (and the settings too).

**5. Why must every value go through `?`, and why are preference keys constants?**

`?` makes the value go to the database as data and not as part of the SQL. This prevents SQL injection and also errors with names like O'Brien. Keys are constants because a key is only a string, so a typo still compiles, then the app reads null or writes to a different key. That causes the "my setting doesn't save" bug.
