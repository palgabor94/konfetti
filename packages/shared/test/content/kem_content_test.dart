import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

/// Schema guard for the shipped kem content pack (spec: 40 locations,
/// 6–10 roles each). Content is reviewed by hand; this catches structure
/// regressions, not wording.
void main() {
  late Map<String, dynamic> pack;

  setUpAll(() {
    final raw = File('assets/content/kem/hu.json').readAsStringSync();
    pack = jsonDecode(raw) as Map<String, dynamic>;
  });

  test('pack metadata', () {
    expect(pack['version'], 1);
    expect(pack['gameId'], 'kem');
    expect(pack['locale'], 'hu');
  });

  test('ships 40 locations with unique ids and names', () {
    final locations = (pack['locations'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    expect(locations, hasLength(40));
    expect(locations.map((l) => l['id']).toSet(), hasLength(40));
    expect(locations.map((l) => l['name']).toSet(), hasLength(40));
  });

  test('every location has 6–10 unique, non-empty roles', () {
    final locations = (pack['locations'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    for (final loc in locations) {
      final roles = (loc['roles'] as List<dynamic>).cast<String>();
      expect(roles.length, inInclusiveRange(6, 10), reason: 'id=${loc['id']}');
      expect(roles.toSet(), hasLength(roles.length),
          reason: 'duplicate role in ${loc['id']}');
      expect(roles.every((r) => r.trim().isNotEmpty), isTrue);
    }
  });
}
