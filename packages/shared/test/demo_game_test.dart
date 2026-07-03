import 'package:konfetti_shared/konfetti_shared.dart';
import 'package:test/test.dart';

void main() {
  const logic = DemoLogic();

  final players = [
    const PlayerInfo(id: 'a', name: 'Anna', avatar: '🦊', isHost: true),
    const PlayerInfo(id: 'b', name: 'Bence', avatar: '🐙', isHost: false),
    const PlayerInfo(id: 'c', name: 'Csenge', avatar: '🦄', isHost: false),
  ];

  GameState setup({int seed = 42}) =>
      logic.setup(players: players, content: const {}, seed: seed);

  GameAction act(String pid, String type, [Map<String, dynamic>? payload]) =>
      GameAction(playerId: pid, type: type, payload: payload ?? const {}, ts: 0);

  group('setup', () {
    test('is deterministic for the same seed', () {
      final a = setup(seed: 7);
      final b = setup(seed: 7);
      expect(a.public, equals(b.public));
      expect(a.private, equals(b.private));
    });

    test('starts in reveal phase with zero scores and a full order', () {
      final s = setup();
      expect(s.public['phase'], DemoLogic.phaseReveal);
      expect(
        (s.public['playerOrder'] as List<dynamic>).toSet(),
        {'a', 'b', 'c'},
      );
      expect(s.public['scores'], {'a': 0, 'b': 0, 'c': 0});
    });

    test('deals every player a private emoji, never leaked into public', () {
      final s = setup();
      for (final p in players) {
        expect(s.private[p.id]?['secretEmoji'], isA<String>());
      }
      expect(s.public.toString(), isNot(contains('secretEmoji')));
    });
  });

  group('reveal phase', () {
    test('pendingReveals lists everyone in order, shrinking after acks', () {
      var s = setup();
      final order = (s.public['playerOrder'] as List<dynamic>).cast<String>();
      expect(logic.pendingReveals(s.public), order);

      s = logic.reduce(s, act(order.first, DemoLogic.actionAckReveal));
      expect(logic.pendingReveals(s.public), order.sublist(1));
    });

    test('double ack is ignored', () {
      var s = setup();
      s = logic.reduce(s, act('a', DemoLogic.actionAckReveal));
      final again = logic.reduce(s, act('a', DemoLogic.actionAckReveal));
      expect(again.public, equals(s.public));
    });

    test('taps are rejected during reveal', () {
      final s = setup();
      final after = logic.reduce(
        s,
        act('a', DemoLogic.actionSubmitTaps, {'count': 10}),
      );
      expect(after.public, equals(s.public));
    });

    test('last ack moves the game to play phase with first player active', () {
      var s = setup();
      expect(s.public['activePid'], isNull);
      for (final p in players) {
        s = logic.reduce(s, act(p.id, DemoLogic.actionAckReveal));
      }
      expect(s.public['phase'], DemoLogic.phasePlay);
      expect(logic.pendingReveals(s.public), isEmpty);
      final order = (s.public['playerOrder'] as List<dynamic>).cast<String>();
      expect(s.public['activePid'], order.first);
    });
  });

  group('play phase', () {
    GameState playPhase() {
      var s = setup();
      for (final p in players) {
        s = logic.reduce(s, act(p.id, DemoLogic.actionAckReveal));
      }
      return s;
    }

    test('only the player at turnIndex may score', () {
      final s = playPhase();
      final order = (s.public['playerOrder'] as List<dynamic>).cast<String>();
      final notFirst = order[1];

      final rejected = logic.reduce(
        s,
        act(notFirst, DemoLogic.actionSubmitTaps, {'count': 30}),
      );
      expect(rejected.public, equals(s.public));

      final accepted = logic.reduce(
        s,
        act(order.first, DemoLogic.actionSubmitTaps, {'count': 30}),
      );
      expect((accepted.public['scores'] as Map<dynamic, dynamic>)[order.first], 30);
      expect(accepted.public['turnIndex'], 1);
      expect(accepted.public['activePid'], order[1]);
    });

    test('malformed payloads never mutate state', () {
      final s = playPhase();
      final order = (s.public['playerOrder'] as List<dynamic>).cast<String>();
      for (final payload in [
        <String, dynamic>{},
        {'count': -1},
        {'count': 'sok'},
        {'count': 3.5},
      ]) {
        final after =
            logic.reduce(s, act(order.first, DemoLogic.actionSubmitTaps, payload));
        expect(after.public, equals(s.public), reason: 'payload: $payload');
      }
    });

    test('tap count is capped at 999', () {
      final s = playPhase();
      final order = (s.public['playerOrder'] as List<dynamic>).cast<String>();
      final after = logic.reduce(
        s,
        act(order.first, DemoLogic.actionSubmitTaps, {'count': 100000}),
      );
      expect((after.public['scores'] as Map<dynamic, dynamic>)[order.first], 999);
    });
  });

  group('full game simulation', () {
    test('reveal → everyone taps → results with correct winner', () {
      var s = setup();
      final order = (s.public['playerOrder'] as List<dynamic>).cast<String>();

      for (final pid in order) {
        s = logic.reduce(s, act(pid, DemoLogic.actionAckReveal));
      }

      final counts = {order[0]: 21, order[1]: 34, order[2]: 13};
      for (final pid in order) {
        expect(logic.isFinished(s), isFalse);
        s = logic.reduce(
          s,
          act(pid, DemoLogic.actionSubmitTaps, {'count': counts[pid]}),
        );
      }

      expect(logic.isFinished(s), isTrue);
      final results = s.public['results'] as Map<dynamic, dynamic>;
      expect(results['winnerIds'], [order[1]]);
      expect(results['scores'], counts);

      final ghost = logic.reduce(
        s,
        act(order[0], DemoLogic.actionSubmitTaps, {'count': 500}),
      );
      expect(ghost.public, equals(s.public));
    });

    test('ties produce multiple winners', () {
      var s = setup();
      final order = (s.public['playerOrder'] as List<dynamic>).cast<String>();
      for (final pid in order) {
        s = logic.reduce(s, act(pid, DemoLogic.actionAckReveal));
      }
      for (final pid in order) {
        s = logic.reduce(s, act(pid, DemoLogic.actionSubmitTaps, {'count': 5}));
      }
      final results = s.public['results'] as Map<dynamic, dynamic>;
      expect((results['winnerIds'] as List<dynamic>).toSet(), order.toSet());
    });
  });
}
