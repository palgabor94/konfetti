import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

/// Schema guard for the shipped hullam content pack (spec: 150 spectrum
/// pairs). Content is reviewed by hand; this catches structure regressions.
void main() {
  late Map<String, dynamic> pack;

  setUpAll(() {
    final raw = File('assets/content/hullam/hu.json').readAsStringSync();
    pack = jsonDecode(raw) as Map<String, dynamic>;
  });

  test('pack metadata', () {
    expect(pack['version'], 1);
    expect(pack['gameId'], 'hullam');
    expect(pack['locale'], 'hu');
  });

  test('ships 150 unique, non-empty spectrum pairs', () {
    final cards =
        (pack['cards'] as List<dynamic>).cast<Map<String, dynamic>>();
    expect(cards, hasLength(150));
    final pairs = cards.map((c) => '${c['left']}|${c['right']}').toSet();
    expect(pairs, hasLength(150));
    for (final c in cards) {
      expect((c['left'] as String).trim(), isNotEmpty);
      expect((c['right'] as String).trim(), isNotEmpty);
      expect(c['left'], isNot(equals(c['right'])));
    }
  });
}
