import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:konfetti_app/games/hullam/spectrum_dial.dart';
import 'package:konfetti_app/main.dart';

void main() {
  testWidgets('hullam co-op plays 7 gated rounds to the results screen',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: KonfettiApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hullámhossz'));
    await tester.pumpAndSettle();

    for (final name in ['Anna', 'Bence']) {
      await tester.enterText(find.byType(TextField), name);
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.widgetWithText(FilledButton, 'Indítás'));
    await tester.pumpAndSettle();

    for (var round = 1; round <= 7; round++) {
      // Psychic gate → clue view with the dial on the secret target.
      await tester.tap(find.text('Itt vagyok, mutasd!'));
      await tester.pumpAndSettle();
      expect(find.text('Te vagy a médium!'), findsOneWidget);
      expect(find.byType(SpectrumDial), findsOneWidget);
      await tester.tap(find.text('Megvan, mondtam!'));
      await tester.pumpAndSettle();

      // Hand-over gate → guesser turns and locks the dial.
      await tester.tap(find.text('Itt vagyok, mutasd!'));
      await tester.pumpAndSettle();
      expect(find.text('Hol a cél a skálán?'), findsOneWidget);
      await tester.drag(find.byType(SpectrumDial), const Offset(40, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rögzítjük!'));
      await tester.pumpAndSettle();

      // Score reveal with the band bloom, then next round.
      expect(find.textContaining('pont'), findsWidgets);
      await tester.tap(find.text('Következő kör'));
      await tester.pumpAndSettle();
    }

    // Co-op: after 7 rounds everyone lands on the shared results screen.
    expect(find.text('Eredmény'), findsOneWidget);
    expect(find.textContaining('Közös pontszám'), findsOneWidget);
    expect(find.text('Új kör'), findsOneWidget);
  });
}
