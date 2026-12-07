import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/favourites_db.dart';
import 'package:people_book/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Person _person(String uuid, String first, String last) => Person(
  uuid: uuid,
  firstName: first,
  lastName: last,
  email: '$first@example.com',
  phone: '000',
  city: 'Leeds',
  country: 'United Kingdom',
  postcode: 'LS1 4AP',
  nat: 'GB',
  age: 30,
  thumbnail: 't.jpg',
  picture: 'l.jpg',
  birthday: DateTime.utc(1996, 5, 4),
  latitude: 53.8,
  longitude: -1.55,
);

void main() {
  late FavouritesDb db;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    db = await FavouritesDb.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() => db.close());

  test(
    'all() returns newest first; adding the same person again keeps count at 2',
    () async {
      final amelia = _person('a', 'Amelia', 'Clarke');
      final lucas = _person('b', 'Lucas', 'Bernard');
      await db.add(amelia, savedAt: DateTime(2026, 1, 1));
      await db.add(lucas, savedAt: DateTime(2026, 1, 2));

      final all = await db.all();
      expect(all.map((p) => p.uuid), ['b', 'a']);
      expect(all.first.birthday, DateTime.utc(1996, 5, 4));

      await db.add(amelia);
      expect(await db.count(), 2);
    },
  );

  test('after remove, isFavourite is false', () async {
    await db.add(_person('a', 'Amelia', 'Clarke'));
    expect(await db.isFavourite('a'), isTrue);

    await db.remove('a');

    expect(await db.isFavourite('a'), isFalse);
    expect(await db.count(), 0);
  });

  test("search with a quote (O'Brien) works and notes are saved", () async {
    await db.add(_person('a', 'Liam', "O'Brien"));
    await db.add(_person('b', 'Emma', 'Jensen'));

    final found = await db.search("O'Bri");
    expect(found.single.uuid, 'a');

    await db.updateNote('a', 'Met at the conference');
    expect(
      (await db.all()).firstWhere((p) => p.uuid == 'a').note,
      'Met at the conference',
    );
  });

  test(
    'a version 1 database upgrades to version 2 and keeps its rows',
    () async {
      final path = '${Directory.systemTemp.createTempSync().path}/v1.db';
      final v1 = await databaseFactoryFfi.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) => db.execute('''
          CREATE TABLE favourites (
            uuid TEXT PRIMARY KEY, first_name TEXT NOT NULL,
            last_name TEXT NOT NULL, email TEXT NOT NULL, phone TEXT NOT NULL,
            city TEXT NOT NULL, country TEXT NOT NULL, postcode TEXT NOT NULL,
            nat TEXT NOT NULL, age INTEGER NOT NULL, thumbnail TEXT NOT NULL,
            picture TEXT NOT NULL, birthday TEXT NOT NULL,
            latitude REAL NOT NULL, longitude REAL NOT NULL, id_value TEXT,
            saved_at INTEGER NOT NULL
          )'''),
        ),
      );
      final row = _person('a', 'Amelia', 'Clarke').toMap()..remove('note');
      await v1.insert('favourites', {...row, 'saved_at': 1});
      await v1.close();

      final upgraded = await FavouritesDb.open(
        factory: databaseFactoryFfi,
        path: path,
      );
      expect(await upgraded.count(), 1);
      await upgraded.updateNote('a', 'Saved before the upgrade');
      expect((await upgraded.all()).single.note, 'Saved before the upgrade');
      await upgraded.close();
    },
  );
}
