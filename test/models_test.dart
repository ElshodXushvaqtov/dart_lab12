import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/people_page.dart';
import 'package:people_book/models/person.dart';

void main() {
  test(
    'fixture gives three people with a String postcode and double coordinates',
    () {
      final json = jsonDecode(
        File('test/fixtures/people.json').readAsStringSync(),
      ) as Map<String, dynamic>;

      final page = PeoplePage.fromJson(json);

      expect(page.people, hasLength(3));
      expect(page.page, 1);
      for (final p in page.people) {
        expect(p.uuid, isNotEmpty);
        expect(p.postcode, isA<String>());
        expect(p.latitude, isA<double>());
        expect(p.longitude, isA<double>());
      }
    },
  );

  test('int postcode and null id.value do not crash', () {
    final json = <String, dynamic>{
      'name': {'title': 'Mr', 'first': 'Noah', 'last': 'Walker'},
      'location': {
        'city': 'Austin',
        'country': 'United States',
        'postcode': 12345,
        'coordinates': {'latitude': '30.2672', 'longitude': '-97.7431'},
      },
      'email': 'noah.walker@example.com',
      'login': {'uuid': 'u-1'},
      'dob': {'date': '1990-01-15T10:00:00.000Z', 'age': 36},
      'phone': '(512) 555-0100',
      'id': {'name': '', 'value': null},
      'picture': {'large': 'l.jpg', 'medium': 'm.jpg', 'thumbnail': 't.jpg'},
      'nat': 'US',
    };

    final p = Person.fromJson(json);

    expect(p.postcode, '12345');
    expect(p.idValue, isNull);
    expect(p.latitude, closeTo(30.2672, 1e-9));
    expect(p.birthday.year, 1990);
    expect(p.fullName, 'Noah Walker');
  });
}
