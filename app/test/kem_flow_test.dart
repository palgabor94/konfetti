import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:konfetti_app/main.dart';

void main() {
  testWidgets('kem runs dealing → questioning → voting → reveal in pass-and-play',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: KonfettiApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kém a csapatban'));
    await tester.pumpAndSettle();

    for (final name in ['Anna', 'Bence', 'Csenge']) {
      await tester.enterText(find.byType(TextField), name);
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.widgetWithText(FilledButton, 'Indítás'));
    await tester.pumpAndSettle();

    // Dealing: three gated role cards; spy and non-spy share the layout.
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Itt vagyok, mutasd!'));
      await tester.pump();
      expect(find.text('Helyszín'), findsOneWidget);
      expect(find.text('Szereped'), findsOneWidget);
      await tester.tap(find.text('Megvan!'));
      await tester.pump();
    }

    // Questioning: table screen with timer and the ask-pair picker.
    // NOTE: plain pump()s only — pumpAndSettle would fast-forward the round
    // timer all the way to the auto vote.
    expect(find.text('Szavazás!'), findsOneWidget);
    await tester.tap(find.widgetWithText(ActionChip, 'Bence'));
    await tester.pump();
    expect(find.textContaining('kérdez'), findsWidgets);

    await tester.tap(find.text('Szavazás!'));
    await tester.pumpAndSettle();

    // Voting: every player gets the gate + a secret ballot.
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Itt vagyok, mutasd!'));
      await tester.pumpAndSettle();
      expect(find.text('Szerinted ki a kém?'), findsOneWidget);
      await tester.tap(find.byType(ListTile).first);
      await tester.pumpAndSettle();
    }

    // Reveal: results header + scoreboard.
    expect(find.text('Eredmény'), findsOneWidget);
    expect(find.textContaining('A kém:'), findsOneWidget);
    expect(find.textContaining('A helyszín:'), findsOneWidget);
    expect(find.text('Új kör'), findsOneWidget);
  });
}
