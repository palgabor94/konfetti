import 'package:konfetti_shared/konfetti_shared.dart';
import 'package:test/test.dart';

void main() {
  const logic = KemLogic();

  final players = [
    const PlayerInfo(id: 'a', name: 'Anna', avatar: '🦊', isHost: true),
    const PlayerInfo(id: 'b', name: 'Bence', avatar: '🐙', isHost: false),
    const PlayerInfo(id: 'c', name: 'Csenge', avatar: '🦄', isHost: false),
    const PlayerInfo(id: 'd', name: 'Dani', avatar: '🐸', isHost: false),
  ];

  final content = {
    'version': 1,
    'locations': [
      {
        'id': 'strand',
        'name': 'Strand',
        'roles': ['Úszómester', 'Fagylaltárus', 'Turista', 'Büfés'],
      },
      {
        'id': 'bank',
        'name': 'Bank',
        'roles': ['Pénztáros', 'Őr', 'Ügyfél', 'Fiókvezető'],
      },
    ],
  };

  GameState setup({int seed = 1}) =>
      logic.setup(players: players, content: content, seed: seed);

  GameAction act(String pid, String type, [Map<String, dynamic>? payload]) =>
      GameAction(playerId: pid, type: type, payload: payload ?? const {}, ts: 0);

  String spyOf(GameState s) =>
      s.private.entries.firstWhere((e) => e.value['isSpy'] == true).key;

  GameState toQuestioning(GameState s) {
    for (final p in players) {
      s = logic.reduce(s, act(p.id, KemLogic.actionAckDeal));
    }
    return s;
  }

  group('setup', () {
    test('deals exactly one spy, same location and distinct roles for others',
        () {
      final s = setup();
      final spies = s.private.values.where((v) => v['isSpy'] == true);
      expect(spies, hasLength(1));

      final nonSpies =
          s.private.values.where((v) => v['isSpy'] != true).toList();
      expect(nonSpies, hasLength(3));
      expect(nonSpies.map((v) => v['locationId']).toSet(), hasLength(1));
      expect(nonSpies.map((v) => v['role']).toSet(), hasLength(3));
    });

    test('public leaks neither the spy nor the location', () {
      final s = setup();
      final publicStr = s.public.toString();
      expect(s.public['phase'], KemLogic.phaseDealing);
      expect(publicStr, isNot(contains('isSpy')));
      final locationName =
          s.private.values.firstWhere((v) => v['isSpy'] != true)['locationName']
              as String;
      // The catalog contains every location NAME (public deck), but nothing
      // may single out the actual one.
      expect(s.public.containsKey('locationId'), isFalse);
      expect(
        (s.public['locationsCatalog'] as List<dynamic>)
            .map((l) => (l as Map<dynamic, dynamic>)['name']),
        contains(locationName),
      );
    });

    test('keeps seat order and is deterministic per seed', () {
      final s = setup(seed: 9);
      expect(s.public['playerOrder'], ['a', 'b', 'c', 'd']);
      expect(setup(seed: 9).private, equals(s.private));
      expect(setup(seed: 9).public, equals(s.public));
    });

    test('throws on empty content', () {
      expect(
        () => logic.setup(players: players, content: const {}, seed: 1),
        throwsArgumentError,
      );
    });
  });

  group('dealing', () {
    test('pendingReveals walks seat order and empties', () {
      var s = setup();
      expect(logic.pendingReveals(s.public), ['a', 'b', 'c', 'd']);
      s = logic.reduce(s, act('a', KemLogic.actionAckDeal));
      s = logic.reduce(s, act('a', KemLogic.actionAckDeal)); // dupe ignored
      expect(logic.pendingReveals(s.public), ['b', 'c', 'd']);
    });

    test('last ack starts questioning', () {
      final s = toQuestioning(setup());
      expect(s.public['phase'], KemLogic.phaseQuestioning);
      expect(s.public['timerSeconds'], KemLogic.defaultTimerSeconds);
    });
  });

  group('questioning', () {
    test('next_asker updates the pair, rejects self-target and unknowns', () {
      var s = toQuestioning(setup());
      s = logic.reduce(s, act('a', KemLogic.actionNextAsker,
          {'askerId': 'b', 'targetId': 'c'}));
      expect(s.public['askerId'], 'b');
      expect(s.public['targetId'], 'c');

      final selfTarget = logic.reduce(s, act('a', KemLogic.actionNextAsker,
          {'askerId': 'c', 'targetId': 'c'}));
      expect(selfTarget.public, equals(s.public));

      final unknown = logic.reduce(s, act('a', KemLogic.actionNextAsker,
          {'askerId': 'x', 'targetId': 'a'}));
      expect(unknown.public, equals(s.public));
    });

    test('call_vote enters voting and starts the seat walk', () {
      final s = logic.reduce(
          toQuestioning(setup()), act('c', KemLogic.actionCallVote));
      expect(s.public['phase'], KemLogic.phaseVoting);
      expect(s.public['voteCalledBy'], 'c');
      expect(s.public['activePid'], 'a');
    });

    test('votes are rejected outside the voting phase', () {
      final s = toQuestioning(setup());
      final after =
          logic.reduce(s, act('a', KemLogic.actionVote, {'suspectId': 'b'}));
      expect(after.public, equals(s.public));
    });
  });

  group('voting', () {
    GameState toVoting(GameState s) =>
        logic.reduce(toQuestioning(s), act('a', KemLogic.actionCallVote));

    test('ballots stay secret until reveal and the walk advances', () {
      var s = toVoting(setup());
      s = logic.reduce(s, act('a', KemLogic.actionVote, {'suspectId': 'b'}));

      expect(s.public.toString(), isNot(contains('suspectId')));
      expect((s.public['voted'] as Map<dynamic, dynamic>)['a'], isTrue);
      expect(s.public['activePid'], 'b');
      expect(s.private['a']?['vote'], 'b');
    });

    test('duplicate and self votes are ignored', () {
      var s = toVoting(setup());
      s = logic.reduce(s, act('a', KemLogic.actionVote, {'suspectId': 'b'}));
      final dupe =
          logic.reduce(s, act('a', KemLogic.actionVote, {'suspectId': 'c'}));
      expect(dupe.public, equals(s.public));
      expect(dupe.private['a']?['vote'], 'b');

      final selfVote =
          logic.reduce(s, act('b', KemLogic.actionVote, {'suspectId': 'b'}));
      expect(selfVote.public, equals(s.public));
    });

    test('majority on the spy: spy caught, caller gets the bonus', () {
      var s = toVoting(setup());
      final spy = spyOf(s);
      final caller = s.public['voteCalledBy'] as String;
      final others = ['a', 'b', 'c', 'd'].where((p) => p != spy);

      for (final pid in ['a', 'b', 'c', 'd']) {
        final suspect = pid == spy ? others.first : spy;
        s = logic.reduce(s, act(pid, KemLogic.actionVote, {'suspectId': suspect}));
      }

      expect(s.public['phase'], KemLogic.phaseReveal);
      expect(logic.isFinished(s), isTrue);
      final results = s.public['results'] as Map<dynamic, dynamic>;
      expect(results['spyId'], spy);
      expect(results['spyWon'], isFalse);
      final scores = (results['scores'] as Map<dynamic, dynamic>);
      expect(scores[spy], 0);
      for (final pid in others) {
        expect(scores[pid], pid == caller ? 2 : 1);
      }
      // Ballots become public at reveal.
      expect(results['votes'], isA<Map<dynamic, dynamic>>());
    });

    test('split vote: spy survives and scores 2', () {
      var s = toVoting(setup());
      final spy = spyOf(s);
      // Everyone votes their right-hand neighbour → 1-1-1-1 tie.
      const order = ['a', 'b', 'c', 'd'];
      for (final (i, pid) in order.indexed) {
        s = logic.reduce(s, act(pid, KemLogic.actionVote,
            {'suspectId': order[(i + 1) % order.length]}));
      }
      final results = s.public['results'] as Map<dynamic, dynamic>;
      expect(results['spyWon'], isTrue);
      expect((results['scores'] as Map<dynamic, dynamic>)[spy], 2);
    });
  });

  group('spy_guess', () {
    test('only the spy may guess, only valid locations count', () {
      final s = toQuestioning(setup());
      final spy = spyOf(s);
      final nonSpy = ['a', 'b', 'c', 'd'].firstWhere((p) => p != spy);

      final fromNonSpy = logic.reduce(
          s, act(nonSpy, KemLogic.actionSpyGuess, {'locationId': 'bank'}));
      expect(fromNonSpy.public, equals(s.public));

      final badLocation = logic.reduce(
          s, act(spy, KemLogic.actionSpyGuess, {'locationId': 'urhajo'}));
      expect(badLocation.public, equals(s.public));
    });

    test('correct guess: spy +2; wrong guess: everyone else +1', () {
      final s = toQuestioning(setup());
      final spy = spyOf(s);
      final actual =
          s.private.values.firstWhere((v) => v['isSpy'] != true)['locationId']
              as String;
      final wrong = actual == 'strand' ? 'bank' : 'strand';

      final won = logic.reduce(
          s, act(spy, KemLogic.actionSpyGuess, {'locationId': actual}));
      final wonResults = won.public['results'] as Map<dynamic, dynamic>;
      expect(wonResults['spyWon'], isTrue);
      expect((wonResults['scores'] as Map<dynamic, dynamic>)[spy], 2);

      final lost = logic.reduce(
          s, act(spy, KemLogic.actionSpyGuess, {'locationId': wrong}));
      final lostResults = lost.public['results'] as Map<dynamic, dynamic>;
      expect(lostResults['spyWon'], isFalse);
      expect((lostResults['scores'] as Map<dynamic, dynamic>)[spy], 0);
      expect(
        (lostResults['scores'] as Map<dynamic, dynamic>)
            .entries
            .where((e) => e.key != spy)
            .map((e) => e.value),
        everyElement(1),
      );
    });

    test('guess also works mid-voting, but not after reveal', () {
      var s = logic.reduce(
          toQuestioning(setup()), act('b', KemLogic.actionCallVote));
      final spy = spyOf(s);
      final finished = logic.reduce(
          s, act(spy, KemLogic.actionSpyGuess, {'locationId': 'bank'}));
      expect(finished.public['phase'], KemLogic.phaseReveal);

      final again = logic.reduce(finished,
          act(spy, KemLogic.actionSpyGuess, {'locationId': 'strand'}));
      expect(again.public, equals(finished.public));
    });
  });
}
