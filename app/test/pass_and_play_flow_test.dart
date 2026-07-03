import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:konfetti_app/main.dart';

void main() {
  testWidgets('demo game runs end-to-end in pass-and-play', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: KonfettiApp()));
    await tester.pumpAndSettle();

    // Game picker → demo game (visible in debug builds).
    expect(find.text('Villámkör (demó)'), findsOneWidget);
    await tester.tap(find.text('Villámkör (demó)'));
    await tester.pumpAndSettle();

    // Player setup: start disabled until enough players.
    final startButton = find.widgetWithText(FilledButton, 'Indítás');
    expect(tester.widget<FilledButton>(startButton).onPressed, isNull);

    for (final name in ['Anna', 'Bence']) {
      await tester.enterText(find.byType(TextField), name);
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
    }
    await tester.tap(startButton);
    await tester.pumpAndSettle();

    // Reveal phase: both players get the hand-over gate + secret + ack.
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text('Itt vagyok, mutasd!'));
      await tester.pumpAndSettle();
      expect(find.text('A titkos kabalád'), findsOneWidget);
      await tester.tap(find.text('Megvan!'));
      await tester.pumpAndSettle();
    }

    // Play phase: each player opens the gate and plays a 5s tap round.
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text('Itt vagyok, mutasd!'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mehet!'));
      await tester.pump();

      await tester.tap(find.text('NYOMD!'));
      await tester.pump();

      for (var s = 0; s < 6; s++) {
        await tester.pump(const Duration(seconds: 1));
      }
      await tester.pumpAndSettle();
    }

    // Results: scoreboard with rematch option.
    expect(find.text('Eredmény'), findsOneWidget);
    expect(find.text('Új kör'), findsOneWidget);

    // Rematch restarts at the reveal gate.
    await tester.tap(find.text('Új kör'));
    await tester.pumpAndSettle();
    expect(find.text('Itt vagyok, mutasd!'), findsOneWidget);
  });
}
