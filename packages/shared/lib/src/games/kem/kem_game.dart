import 'dart:math';

import '../../game_session.dart';
import '../../party_game.dart';

/// „Kém a csapatban" — Spyfall-mechanic social deduction.
/// Spec: docs/games/kem_a_csapatban.md
class KemGame implements PartyGame {
  const KemGame();

  @override
  String get id => 'kem';

  @override
  GameModes get supportedModes => GameModes.both;

  @override
  int get minPlayers => 3;

  @override
  int get maxPlayers => 8;

  @override
  int get typicalMinutes => 8;

  @override
  bool get needsServerDeal => false;

  @override
  GameLogic get logic => const KemLogic();
}

class KemLogic implements GameLogic, PrivateRevealPolicy {
  const KemLogic();

  static const String actionAckDeal = 'ack_deal';
  static const String actionNextAsker = 'next_asker';
  static const String actionCallVote = 'call_vote';
  static const String actionVote = 'vote';
  static const String actionSpyGuess = 'spy_guess';

  static const phaseDealing = 'dealing';
  static const phaseQuestioning = 'questioning';
  static const phaseVoting = 'voting';
  static const phaseReveal = 'reveal';

  static const defaultTimerSeconds = 480; // 8:00, configurable 5–10 min later

  @override
  GameState setup({
    required List<PlayerInfo> players,
    required Map<String, dynamic> content,
    required int seed,
  }) {
    final locations = (content['locations'] as List<dynamic>?)
            ?.cast<Map<String, dynamic>>() ??
        const [];
    if (locations.isEmpty) {
      throw ArgumentError('kem content pack has no locations');
    }

    final rng = Random(seed);
    final location = locations[rng.nextInt(locations.length)];
    final roles = (location['roles'] as List<dynamic>).cast<String>().toList()
      ..shuffle(rng);
    final spyId = players[rng.nextInt(players.length)].id;

    // Seat order as given — dealing and voting walk the table naturally.
    final order = players.map((p) => p.id).toList();

    var roleIndex = 0;
    final private = <String, Map<String, dynamic>>{
      for (final p in players)
        p.id: p.id == spyId
            ? {'isSpy': true}
            : {
                'locationId': location['id'],
                'locationName': location['name'],
                'role': roles[roleIndex++ % roles.length],
              },
    };
    // The spy's identity must never be derivable from public; the actual
    // location lives only in private slices and in the reveal results.
    return GameState(
      public: {
        'gameId': 'kem',
        'phase': phaseDealing,
        'playerOrder': order,
        'dealt': {for (final p in players) p.id: false},
        'askerId': order[rng.nextInt(order.length)],
        'targetId': null,
        'timerSeconds': defaultTimerSeconds,
        // The deck is public knowledge (like the printed card list in the
        // original) — the spy bluffs from this, and guesses against it.
        'locationsCatalog': [
          for (final loc in locations)
            {'id': loc['id'], 'name': loc['name']},
        ],
        'voteCalledBy': null,
        'voted': {for (final p in players) p.id: false},
        'activePid': null,
        'scores': {for (final p in players) p.id: 0},
      },
      private: private,
    );
  }

  @override
  GameState reduce(GameState state, GameAction action) {
    switch (action.type) {
      case actionAckDeal:
        return _ackDeal(state, action);
      case actionNextAsker:
        return _nextAsker(state, action);
      case actionCallVote:
        return _callVote(state, action);
      case actionVote:
        return _vote(state, action);
      case actionSpyGuess:
        return _spyGuess(state, action);
      default:
        return state;
    }
  }

  GameState _ackDeal(GameState state, GameAction action) {
    if (state.public['phase'] != phaseDealing) return state;
    final dealt =
        (state.public['dealt'] as Map<dynamic, dynamic>).cast<String, bool>();
    if (dealt[action.playerId] != false) return state;

    final nextDealt = {...dealt, action.playerId: true};
    final allDealt = nextDealt.values.every((v) => v);
    return GameState(
      public: {
        ...state.public,
        'dealt': nextDealt,
        if (allDealt) 'phase': phaseQuestioning,
      },
      private: state.private,
    );
  }

  /// The ask-pair is a table aid shown on the host screen, not a scored rule
  /// — any player may move it (in pass-and-play taps aren't attributable).
  GameState _nextAsker(GameState state, GameAction action) {
    if (state.public['phase'] != phaseQuestioning) return state;
    final order = (state.public['playerOrder'] as List<dynamic>).cast<String>();
    final askerId = action.payload['askerId'];
    final targetId = action.payload['targetId'];
    if (!order.contains(askerId) || !order.contains(targetId)) return state;
    if (askerId == targetId) return state;

    return GameState(
      public: {...state.public, 'askerId': askerId, 'targetId': targetId},
      private: state.private,
    );
  }

  GameState _callVote(GameState state, GameAction action) {
    if (state.public['phase'] != phaseQuestioning) return state;
    final order = (state.public['playerOrder'] as List<dynamic>).cast<String>();
    if (!order.contains(action.playerId)) return state;

    return GameState(
      public: {
        ...state.public,
        'phase': phaseVoting,
        'voteCalledBy': action.playerId,
        'activePid': order.first,
      },
      private: state.private,
    );
  }

  GameState _vote(GameState state, GameAction action) {
    if (state.public['phase'] != phaseVoting) return state;
    final voted =
        (state.public['voted'] as Map<dynamic, dynamic>).cast<String, bool>();
    if (voted[action.playerId] != false) return state;

    final order = (state.public['playerOrder'] as List<dynamic>).cast<String>();
    final suspectId = action.payload['suspectId'];
    if (suspectId is! String ||
        !order.contains(suspectId) ||
        suspectId == action.playerId) {
      return state;
    }

    // Secret ballot: the vote lives in the voter's private slice until
    // reveal — the host screen must not leak who voted for whom.
    final nextPrivate = {
      ...state.private,
      action.playerId: {...?state.private[action.playerId], 'vote': suspectId},
    };
    final nextVoted = {...voted, action.playerId: true};

    if (nextVoted.values.any((v) => !v)) {
      final nextActive = order.firstWhere((pid) => nextVoted[pid] == false);
      return GameState(
        public: {...state.public, 'voted': nextVoted, 'activePid': nextActive},
        private: nextPrivate,
      );
    }
    return _revealAfterVote(state, nextVoted, nextPrivate);
  }

  GameState _revealAfterVote(
    GameState state,
    Map<String, bool> voted,
    Map<String, Map<String, dynamic>> private,
  ) {
    final order = (state.public['playerOrder'] as List<dynamic>).cast<String>();
    final spyId = _spyId(private);
    final votes = {
      for (final pid in order) pid: private[pid]?['vote'] as String?,
    };

    final counts = <String, int>{};
    for (final suspect in votes.values.whereType<String>()) {
      counts[suspect] = (counts[suspect] ?? 0) + 1;
    }
    final maxVotes = counts.values.fold(0, max);
    final top = [
      for (final e in counts.entries)
        if (e.value == maxVotes) e.key,
    ];
    final spyCaught = top.length == 1 && top.single == spyId;

    final voteCalledBy = state.public['voteCalledBy'] as String?;
    final scores = <String, int>{
      for (final pid in order)
        pid: spyCaught
            ? (pid == spyId
                ? 0
                : 1 + (pid == voteCalledBy ? 1 : 0))
            : (pid == spyId ? 2 : 0),
    };

    return _finish(state, private, spyId: spyId, spyWon: !spyCaught,
        scores: scores, votes: votes, spyGuess: null);
  }

  GameState _spyGuess(GameState state, GameAction action) {
    final phase = state.public['phase'];
    if (phase != phaseQuestioning && phase != phaseVoting) return state;
    final spyId = _spyId(state.private);
    if (action.playerId != spyId) return state;

    final guess = action.payload['locationId'];
    final catalog = (state.public['locationsCatalog'] as List<dynamic>)
        .cast<Map<dynamic, dynamic>>();
    if (guess is! String || !catalog.any((l) => l['id'] == guess)) {
      return state;
    }

    final order = (state.public['playerOrder'] as List<dynamic>).cast<String>();
    final actualLocationId = _locationId(state.private);
    final guessedRight = guess == actualLocationId;
    final scores = <String, int>{
      for (final pid in order)
        pid: guessedRight ? (pid == spyId ? 2 : 0) : (pid == spyId ? 0 : 1),
    };

    return _finish(state, state.private, spyId: spyId, spyWon: guessedRight,
        scores: scores, votes: null, spyGuess: guess);
  }

  GameState _finish(
    GameState state,
    Map<String, Map<String, dynamic>> private, {
    required String spyId,
    required bool spyWon,
    required Map<String, int> scores,
    required Map<String, String?>? votes,
    required String? spyGuess,
  }) {
    final maxScore = scores.values.fold(0, max);
    return GameState(
      public: {
        ...state.public,
        'phase': phaseReveal,
        'activePid': null,
        'scores': scores,
        'results': {
          'spyId': spyId,
          'locationId': _locationId(private),
          'locationName': _locationName(private),
          'spyWon': spyWon,
          'scores': scores,
          'winnerIds': [
            for (final e in scores.entries)
              if (e.value == maxScore && maxScore > 0) e.key,
          ],
          'votes': ?votes,
          'spyGuess': ?spyGuess,
        },
      },
      private: private,
    );
  }

  String _spyId(Map<String, Map<String, dynamic>> private) =>
      private.entries.firstWhere((e) => e.value['isSpy'] == true).key;

  String? _locationId(Map<String, Map<String, dynamic>> private) =>
      private.values.firstWhere((v) => v['isSpy'] != true)['locationId']
          as String?;

  String? _locationName(Map<String, Map<String, dynamic>> private) =>
      private.values.firstWhere((v) => v['isSpy'] != true)['locationName']
          as String?;

  @override
  bool isFinished(GameState state) => state.public['phase'] == phaseReveal;

  @override
  List<String> pendingReveals(Map<String, dynamic> publicState) {
    if (publicState['phase'] != phaseDealing) return const [];
    final dealt =
        (publicState['dealt'] as Map<dynamic, dynamic>).cast<String, bool>();
    final order =
        (publicState['playerOrder'] as List<dynamic>).cast<String>();
    return [
      for (final pid in order)
        if (dealt[pid] == false) pid,
    ];
  }
}
