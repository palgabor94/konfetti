import 'dart:math';

import '../../game_session.dart';
import '../../party_game.dart';

/// M0 fixture game proving the shell + session + reducer loop end-to-end.
///
/// Flow: every player privately sees a secret mascot emoji (exercises the
/// PrivateRevealGate), then in turn order plays a tap-frenzy round; the tap
/// count is their score. Highest score wins.
///
/// Not shipped to players — it stays behind a debug flag in the registry.
class DemoGame implements PartyGame {
  const DemoGame();

  @override
  String get id => 'demo';

  @override
  GameModes get supportedModes => GameModes.both;

  @override
  int get minPlayers => 2;

  @override
  int get maxPlayers => 8;

  @override
  int get typicalMinutes => 2;

  @override
  bool get needsServerDeal => false;

  @override
  GameLogic get logic => const DemoLogic();
}

class DemoLogic implements GameLogic, PrivateRevealPolicy {
  const DemoLogic();

  static const String actionAckReveal = 'ack_reveal';
  static const String actionSubmitTaps = 'submit_taps';

  static const phaseReveal = 'reveal';
  static const phasePlay = 'play';
  static const phaseResults = 'results';

  static const _fallbackEmojis = [
    '🦊', '🐙', '🦄', '🐸', '🦁', '🐼', '🦉', '🐳',
  ];

  @override
  GameState setup({
    required List<PlayerInfo> players,
    required Map<String, dynamic> content,
    required int seed,
  }) {
    final rng = Random(seed);
    final emojis = [
      ...(content['emojis'] as List<dynamic>? ?? _fallbackEmojis).cast<String>(),
    ]..shuffle(rng);
    final order = players.map((p) => p.id).toList()..shuffle(rng);

    return GameState(
      public: {
        'gameId': 'demo',
        'phase': phaseReveal,
        'playerOrder': order,
        'revealed': {for (final p in players) p.id: false},
        'turnIndex': 0,
        'scores': {for (final p in players) p.id: 0},
        // Shell convention: whose device-turn it is (pass-and-play hand-over).
        'activePid': null,
      },
      private: {
        for (final (i, p) in players.indexed)
          p.id: {'secretEmoji': emojis[i % emojis.length]},
      },
    );
  }

  @override
  GameState reduce(GameState state, GameAction action) {
    switch (action.type) {
      case actionAckReveal:
        return _ackReveal(state, action);
      case actionSubmitTaps:
        return _submitTaps(state, action);
      default:
        return state;
    }
  }

  GameState _ackReveal(GameState state, GameAction action) {
    if (state.public['phase'] != phaseReveal) return state;
    final revealed =
        (state.public['revealed'] as Map<dynamic, dynamic>).cast<String, bool>();
    if (revealed[action.playerId] != false) return state;

    final nextRevealed = {...revealed, action.playerId: true};
    final allDone = nextRevealed.values.every((v) => v);
    final order = (state.public['playerOrder'] as List<dynamic>).cast<String>();
    return GameState(
      public: {
        ...state.public,
        'revealed': nextRevealed,
        if (allDone) 'phase': phasePlay,
        if (allDone) 'activePid': order.first,
      },
      private: state.private,
    );
  }

  GameState _submitTaps(GameState state, GameAction action) {
    if (state.public['phase'] != phasePlay) return state;
    final order = (state.public['playerOrder'] as List<dynamic>).cast<String>();
    final turnIndex = state.public['turnIndex'] as int;
    if (order[turnIndex] != action.playerId) return state;

    final count = action.payload['count'];
    if (count is! int || count < 0) return state;

    final scores =
        (state.public['scores'] as Map<dynamic, dynamic>).cast<String, int>();
    final nextScores = {...scores, action.playerId: min(count, 999)};
    final nextTurn = turnIndex + 1;
    final finished = nextTurn >= order.length;

    return GameState(
      public: {
        ...state.public,
        'scores': nextScores,
        'turnIndex': nextTurn,
        'activePid': finished ? null : order[nextTurn],
        if (finished) 'phase': phaseResults,
        if (finished) 'results': _results(nextScores),
      },
      private: state.private,
    );
  }

  Map<String, dynamic> _results(Map<String, int> scores) {
    final top = scores.values.reduce(max);
    return {
      'scores': scores,
      'winnerIds': [
        for (final e in scores.entries)
          if (e.value == top) e.key,
      ],
    };
  }

  @override
  bool isFinished(GameState state) => state.public['phase'] == phaseResults;

  @override
  List<String> pendingReveals(Map<String, dynamic> publicState) {
    if (publicState['phase'] != phaseReveal) return const [];
    final revealed =
        (publicState['revealed'] as Map<dynamic, dynamic>).cast<String, bool>();
    final order = (publicState['playerOrder'] as List<dynamic>).cast<String>();
    return [
      for (final pid in order)
        if (revealed[pid] == false) pid,
    ];
  }
}
