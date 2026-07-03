import 'dart:math';

import '../../game_session.dart';
import '../../party_game.dart';

/// „Hullámhossz" — Wavelength-mechanic spectrum guessing.
/// Spec: docs/games/hullamhossz.md
class HullamGame implements PartyGame {
  const HullamGame();

  @override
  String get id => 'hullam';

  @override
  GameModes get supportedModes => GameModes.both;

  @override
  int get minPlayers => 2;

  @override
  int get maxPlayers => 8;

  @override
  int get typicalMinutes => 15;

  @override
  bool get needsServerDeal => false;

  @override
  GameLogic get logic => const HullamLogic();
}

class HullamLogic implements GameLogic, PrivateRevealPolicy {
  const HullamLogic();

  static const String actionClueGiven = 'clue_given';
  static const String actionSetGuess = 'set_guess';
  static const String actionLockGuess = 'lock_guess';
  static const String actionNextRound = 'next_round';

  static const phaseClue = 'clue';
  static const phaseGuess = 'guess';
  static const phaseScore = 'score';
  static const phaseResults = 'results';

  static const modeTeams = 'teams';
  static const modeCoop = 'coop';

  /// Teams play to 10; 2–3 players play the 7-round co-op variant.
  static const targetScore = 10;
  static const coopRounds = 7;

  /// Distance bands → points (spec: 4/3/2 by distance, 0 outside).
  static int pointsFor(int target, int guess) {
    final d = (target - guess).abs();
    if (d <= 5) return 4;
    if (d <= 15) return 3;
    if (d <= 25) return 2;
    return 0;
  }

  @override
  GameState setup({
    required List<PlayerInfo> players,
    required Map<String, dynamic> content,
    required int seed,
  }) {
    final cards =
        (content['cards'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ??
            const [];
    if (cards.isEmpty) {
      throw ArgumentError('hullam content pack has no cards');
    }

    final rng = Random(seed);
    final order = players.map((p) => p.id).toList();
    final mode = players.length >= 4 ? modeTeams : modeCoop;
    final deck = List<int>.generate(cards.length, (i) => i)..shuffle(rng);

    final public = <String, dynamic>{
      'gameId': 'hullam',
      'phase': phaseClue,
      'mode': mode,
      'round': 1,
      'playerOrder': order,
      // The full shuffled deck order is only indices — card texts come from
      // content; storing indices keeps rounds deterministic and rematch-safe.
      'deck': deck,
      'card': _cardAt(cards, deck, 1),
      'cards': cards, // public knowledge, like the printed card box
      'psychicId': order.first,
      'clueGiven': false,
      'dialGuess': 50,
      'reveal': null,
      'activePid': null,
      if (mode == modeTeams) 'teams': _splitTeams(order),
      'scores': mode == modeTeams ? {'A': 0, 'B': 0} : {'coop': 0},
    };

    return GameState(
      public: public,
      private: {
        order.first: {'target': _targetFor(seed, 1)},
      },
    );
  }

  Map<String, List<String>> _splitTeams(List<String> order) => {
        'A': [
          for (final (i, pid) in order.indexed)
            if (i.isEven) pid,
        ],
        'B': [
          for (final (i, pid) in order.indexed)
            if (i.isOdd) pid,
        ],
      };

  Map<String, dynamic> _cardAt(
    List<Map<String, dynamic>> cards,
    List<int> deck,
    int round,
  ) {
    final card = cards[deck[(round - 1) % deck.length]];
    return {'left': card['left'], 'right': card['right']};
  }

  /// Per-round target, derived from the seed so the reducer stays pure.
  static int _targetFor(int seed, int round) =>
      Random(seed ^ (round * 7919)).nextInt(101);

  @override
  GameState reduce(GameState state, GameAction action) {
    switch (action.type) {
      case actionClueGiven:
        return _clueGiven(state, action);
      case actionSetGuess:
        return _setGuess(state, action);
      case actionLockGuess:
        return _lockGuess(state, action);
      case actionNextRound:
        return _nextRound(state, action);
      default:
        return state;
    }
  }

  bool _mayGuess(GameState state, String pid) {
    final psychicId = state.public['psychicId'] as String;
    if (pid == psychicId) return false;
    final order = (state.public['playerOrder'] as List<dynamic>).cast<String>();
    if (!order.contains(pid)) return false;
    if (state.public['mode'] == modeTeams) {
      final teams = (state.public['teams'] as Map<dynamic, dynamic>);
      final teamOfPsychic = _teamOf(teams, psychicId);
      return _teamOf(teams, pid) == teamOfPsychic;
    }
    return true;
  }

  String _teamOf(Map<dynamic, dynamic> teams, String pid) =>
      (teams['A'] as List<dynamic>).contains(pid) ? 'A' : 'B';

  GameState _clueGiven(GameState state, GameAction action) {
    if (state.public['phase'] != phaseClue) return state;
    if (action.playerId != state.public['psychicId']) return state;
    // Point the pass-and-play hand-over at the first eligible guesser; any
    // eligible guesser may still act (multi-device guessing is communal).
    final order = (state.public['playerOrder'] as List<dynamic>).cast<String>();
    final next = GameState(
      public: {...state.public, 'phase': phaseGuess, 'clueGiven': true},
      private: state.private,
    );
    final firstGuesser = order.firstWhere((pid) => _mayGuess(next, pid));
    return GameState(
      public: {...next.public, 'activePid': firstGuesser},
      private: next.private,
    );
  }

  GameState _setGuess(GameState state, GameAction action) {
    if (state.public['phase'] != phaseGuess) return state;
    if (!_mayGuess(state, action.playerId)) return state;
    final value = action.payload['value'];
    if (value is! int || value < 0 || value > 100) return state;
    return GameState(
      public: {...state.public, 'dialGuess': value},
      private: state.private,
    );
  }

  GameState _lockGuess(GameState state, GameAction action) {
    if (state.public['phase'] != phaseGuess) return state;
    if (!_mayGuess(state, action.playerId)) return state;

    final psychicId = state.public['psychicId'] as String;
    final target = state.private[psychicId]?['target'] as int;
    final guess = state.public['dialGuess'] as int;
    final points = pointsFor(target, guess);

    final scores =
        (state.public['scores'] as Map<dynamic, dynamic>).cast<String, int>();
    final scoreKey = state.public['mode'] == modeTeams
        ? _teamOf(state.public['teams'] as Map<dynamic, dynamic>, psychicId)
        : 'coop';
    final nextScores = {...scores, scoreKey: (scores[scoreKey] ?? 0) + points};

    return GameState(
      public: {
        ...state.public,
        'phase': phaseScore,
        'activePid': null,
        'scores': nextScores,
        'reveal': {'target': target, 'points': points},
      },
      private: state.private,
    );
  }

  GameState _nextRound(GameState state, GameAction action) {
    if (state.public['phase'] != phaseScore) return state;
    final order = (state.public['playerOrder'] as List<dynamic>).cast<String>();
    if (!order.contains(action.playerId)) return state;

    final round = state.public['round'] as int;
    final scores =
        (state.public['scores'] as Map<dynamic, dynamic>).cast<String, int>();
    final mode = state.public['mode'] as String;

    final done = mode == modeTeams
        ? scores.values.any((s) => s >= targetScore)
        : round >= coopRounds;
    if (done) return _finish(state, scores, order);

    final nextRoundNo = round + 1;
    final cards = (state.public['cards'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    final deck = (state.public['deck'] as List<dynamic>).cast<int>();
    final psychicId = order[(nextRoundNo - 1) % order.length];
    // Chain the target off the previous one: deterministic without keeping
    // the seed anywhere public (public + seed would let a cheater derive it).
    final prevPsychic = state.public['psychicId'] as String;
    final prevTarget = state.private[prevPsychic]?['target'] as int? ?? 0;
    final target = _targetFor(prevTarget + 1, nextRoundNo);

    return GameState(
      public: {
        ...state.public,
        'phase': phaseClue,
        'round': nextRoundNo,
        'card': _cardAt(cards, deck, nextRoundNo),
        'psychicId': psychicId,
        'clueGiven': false,
        'dialGuess': 50,
        'reveal': null,
        'activePid': null,
      },
      private: {psychicId: {'target': target}},
    );
  }

  GameState _finish(
    GameState state,
    Map<String, int> scores,
    List<String> order,
  ) {
    final mode = state.public['mode'] as String;
    final perPlayer = <String, int>{};
    List<String> winnerIds;

    if (mode == modeTeams) {
      final teams = state.public['teams'] as Map<dynamic, dynamic>;
      for (final pid in order) {
        perPlayer[pid] = scores[_teamOf(teams, pid)] ?? 0;
      }
      final best = scores.values.fold(0, max);
      winnerIds = [
        for (final pid in order)
          if ((scores[_teamOf(teams, pid)] ?? 0) == best) pid,
      ];
    } else {
      for (final pid in order) {
        perPlayer[pid] = scores['coop'] ?? 0;
      }
      winnerIds = order; // co-op: everyone owns the shared score
    }

    return GameState(
      public: {
        ...state.public,
        'phase': phaseResults,
        'results': {
          'mode': mode,
          'scores': perPlayer,
          'teamScores': scores,
          'winnerIds': winnerIds,
        },
      },
      private: state.private,
    );
  }

  @override
  bool isFinished(GameState state) => state.public['phase'] == phaseResults;

  @override
  List<String> pendingReveals(Map<String, dynamic> publicState) {
    if (publicState['phase'] != phaseClue) return const [];
    if (publicState['clueGiven'] == true) return const [];
    return [publicState['psychicId'] as String];
  }
}
