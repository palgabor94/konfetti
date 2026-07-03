import 'package:konfetti_shared/konfetti_shared.dart';
import 'package:test/test.dart';

void main() {
  const logic = HullamLogic();

  PlayerInfo player(String id, String name, {bool host = false}) =>
      PlayerInfo(id: id, name: name, avatar: '🦊', isHost: host);

  final four = [
    player('a', 'Anna', host: true),
    player('b', 'Bence'),
    player('c', 'Csenge'),
    player('d', 'Dani'),
  ];
  final two = [player('a', 'Anna', host: true), player('b', 'Bence')];

  final content = {
    'version': 1,
    'cards': [
      {'left': 'hideg', 'right': 'meleg'},
      {'left': 'olcsó', 'right': 'drága'},
      {'left': 'halk', 'right': 'hangos'},
    ],
  };

  GameState setup(List<PlayerInfo> players, {int seed = 5}) =>
      logic.setup(players: players, content: content, seed: seed);

  GameAction act(String pid, String type, [Map<String, dynamic>? payload]) =>
      GameAction(playerId: pid, type: type, payload: payload ?? const {}, ts: 0);

  int targetOf(GameState s) {
    final psychic = s.public['psychicId'] as String;
    return s.private[psychic]!['target'] as int;
  }

  group('setup', () {
    test('4+ players → two alternating teams, first player is psychic', () {
      final s = setup(four);
      expect(s.public['mode'], HullamLogic.modeTeams);
      expect(s.public['teams'], {
        'A': ['a', 'c'],
        'B': ['b', 'd'],
      });
      expect(s.public['psychicId'], 'a');
      expect(s.public['scores'], {'A': 0, 'B': 0});
      expect(s.public['phase'], HullamLogic.phaseClue);
    });

    test('2–3 players → co-op with a shared score', () {
      final s = setup(two);
      expect(s.public['mode'], HullamLogic.modeCoop);
      expect(s.public['scores'], {'coop': 0});
    });

    test('target is only in the psychic private slice, in 0..100', () {
      final s = setup(four);
      expect(s.private.keys, ['a']);
      expect(targetOf(s), inInclusiveRange(0, 100));
      expect(s.public.toString(), isNot(contains('target')));
      expect(s.public['dialGuess'], 50);
    });

    test('deterministic per seed, card comes from the deck', () {
      final a = setup(four, seed: 11);
      final b = setup(four, seed: 11);
      expect(a.public, equals(b.public));
      expect(a.private, equals(b.private));
      expect((a.public['card'] as Map<dynamic, dynamic>).keys.toSet(),
          {'left', 'right'});
    });

    test('throws on empty content', () {
      expect(
        () => logic.setup(players: four, content: const {}, seed: 1),
        throwsArgumentError,
      );
    });
  });

  group('clue phase', () {
    test('only the psychic is gated and only they can ack', () {
      var s = setup(four);
      expect(logic.pendingReveals(s.public), ['a']);

      final wrongActor = logic.reduce(s, act('b', HullamLogic.actionClueGiven));
      expect(wrongActor.public, equals(s.public));

      s = logic.reduce(s, act('a', HullamLogic.actionClueGiven));
      expect(s.public['phase'], HullamLogic.phaseGuess);
      expect(logic.pendingReveals(s.public), isEmpty);
      // Hand-over pointer lands on the psychic's first teammate.
      expect(s.public['activePid'], 'c');
    });

    test('guessing before the clue is rejected', () {
      final s = setup(four);
      final after =
          logic.reduce(s, act('c', HullamLogic.actionSetGuess, {'value': 10}));
      expect(after.public, equals(s.public));
    });
  });

  group('guess phase', () {
    GameState guessPhase(List<PlayerInfo> players) {
      final s = setup(players);
      return logic.reduce(
          s, act(s.public['psychicId'] as String, HullamLogic.actionClueGiven));
    }

    test('teammates may move the dial; psychic and other team may not', () {
      var s = guessPhase(four); // psychic a (team A), teammate c
      final moved =
          logic.reduce(s, act('c', HullamLogic.actionSetGuess, {'value': 80}));
      expect(moved.public['dialGuess'], 80);

      for (final pid in ['a', 'b', 'd']) {
        final rejected = logic.reduce(
            moved, act(pid, HullamLogic.actionSetGuess, {'value': 10}));
        expect(rejected.public['dialGuess'], 80, reason: 'actor $pid');
      }
    });

    test('invalid dial values are ignored', () {
      final s = guessPhase(four);
      for (final value in [-1, 101, 'sok', 3.5, null]) {
        final after = logic.reduce(
            s, act('c', HullamLogic.actionSetGuess, {'value': value}));
        expect(after.public['dialGuess'], 50, reason: 'value $value');
      }
    });

    test('lock_guess scores by distance bands (4/3/2/0)', () {
      for (final (distance, points) in [(0, 4), (5, 4), (6, 3), (15, 3), (16, 2), (25, 2), (26, 0)]) {
        final s = guessPhase(four);
        final target = targetOf(s);
        final guess = target <= 50 ? target + distance : target - distance;

        var after = logic.reduce(
            s, act('c', HullamLogic.actionSetGuess, {'value': guess}));
        after = logic.reduce(after, act('c', HullamLogic.actionLockGuess));

        expect(after.public['phase'], HullamLogic.phaseScore);
        final reveal = after.public['reveal'] as Map<dynamic, dynamic>;
        expect(reveal['target'], target);
        expect(reveal['points'], points, reason: 'distance $distance');
        expect((after.public['scores'] as Map<dynamic, dynamic>)['A'], points);
      }
    });
  });

  group('rounds and endgame', () {
    String guesserFor(GameState s) {
      final psychic = s.public['psychicId'] as String;
      final order = (s.public['playerOrder'] as List<dynamic>).cast<String>();
      if (s.public['mode'] == HullamLogic.modeTeams) {
        final teams = s.public['teams'] as Map<dynamic, dynamic>;
        final teamA = (teams['A'] as List<dynamic>).cast<String>();
        final own = teamA.contains(psychic)
            ? teamA
            : (teams['B'] as List<dynamic>).cast<String>();
        return own.firstWhere((pid) => pid != psychic);
      }
      return order.firstWhere((pid) => pid != psychic);
    }

    GameState playRound(GameState s, {required int guessOffset}) {
      final psychic = s.public['psychicId'] as String;
      final target = s.private[psychic]!['target'] as int;
      final guess =
          (target <= 50 ? target + guessOffset : target - guessOffset);
      final guesser = guesserFor(s);

      s = logic.reduce(s, act(psychic, HullamLogic.actionClueGiven));
      s = logic.reduce(
          s, act(guesser, HullamLogic.actionSetGuess, {'value': guess}));
      return logic.reduce(s, act(guesser, HullamLogic.actionLockGuess));
    }

    test('next_round rotates psychic, deals new card and target', () {
      var s = setup(four);
      final firstCard = s.public['card'];
      s = playRound(s, guessOffset: 30); // 0 points, no early win
      s = logic.reduce(s, act('a', HullamLogic.actionNextRound));

      expect(s.public['phase'], HullamLogic.phaseClue);
      expect(s.public['round'], 2);
      expect(s.public['psychicId'], 'b');
      expect(s.public['card'], isNot(equals(firstCard)));
      expect(s.public['dialGuess'], 50);
      expect(s.public['reveal'], isNull);
      expect(s.private.keys, ['b']);
      expect(targetOf(s), inInclusiveRange(0, 100));
    });

    test('teams: reaching 10 ends the game with the team as winners', () {
      var s = setup(four);
      // Perfect guesses: 4 points each; A scores rounds 1,3,5 (psychic a,c,a…)
      for (var i = 0; i < 8; i++) {
        s = playRound(s, guessOffset: 0);
        s = logic.reduce(s, act('a', HullamLogic.actionNextRound));
        if (logic.isFinished(s)) break;
      }
      expect(logic.isFinished(s), isTrue);
      final results = s.public['results'] as Map<dynamic, dynamic>;
      final teamScores = results['teamScores'] as Map<dynamic, dynamic>;
      expect(teamScores.values.any((v) => (v as int) >= 10), isTrue);
      expect(results['winnerIds'], isNotEmpty);
    });

    test('co-op: exactly 7 rounds, everyone wins together', () {
      var s = setup(two);
      for (var round = 1; round <= HullamLogic.coopRounds; round++) {
        expect(s.public['round'], round);
        s = playRound(s, guessOffset: 10); // 3 points
        s = logic.reduce(s, act('a', HullamLogic.actionNextRound));
      }
      expect(logic.isFinished(s), isTrue);
      final results = s.public['results'] as Map<dynamic, dynamic>;
      expect((results['teamScores'] as Map<dynamic, dynamic>)['coop'],
          HullamLogic.coopRounds * 3);
      expect(results['winnerIds'], ['a', 'b']);
    });

    test('next_round outside the score phase is ignored', () {
      final s = setup(four);
      final after = logic.reduce(s, act('a', HullamLogic.actionNextRound));
      expect(after.public, equals(s.public));
    });
  });
}
