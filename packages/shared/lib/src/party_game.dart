/// Supported play modes for a game module.
enum GameModes { passAndPlay, multiDevice, both }

/// Contract every game module implements. The shell discovers games through
/// a registry of these; nothing else in the app knows about concrete games.
abstract class PartyGame {
  /// Stable id, used in RTDB (`meta.gameId`), entitlements (`game.<id>`),
  /// content paths and analytics. Lowercase snake_case, never change it.
  String get id;

  GameModes get supportedModes;

  int get minPlayers; // shell enforces 2..8 overall
  int get maxPlayers;

  /// Approximate round length in minutes, shown on the game card.
  int get typicalMinutes;

  /// Pure rules engine. Must be side-effect free and fully unit-testable.
  GameLogic get logic;

  /// Whether starting requires the server to deal secrets the host must not
  /// see client-side (e.g. werewolf roles). If true, HostSession calls the
  /// `dealSecretRoles` function instead of dealing locally.
  bool get needsServerDeal => false;
}

/// Pure reducer: the single source of truth for game rules.
///
/// State and actions are plain JSON-serializable maps at this layer; each
/// game wraps them in typed models internally. Keeping the boundary as JSON
/// means the same reducer runs against local state (pass-and-play) and RTDB
/// snapshots (host) without translation.
abstract class GameLogic {
  /// Initial public/private state for the given players and content pack.
  GameState setup({
    required List<PlayerInfo> players,
    required Map<String, dynamic> content,
    required int seed,
  });

  /// Applies one action. MUST validate the actor and phase; invalid actions
  /// return the input state unchanged (idempotent, never throws in prod).
  GameState reduce(GameState state, GameAction action);

  /// True when the round is over and results are in `public.results`.
  bool isFinished(GameState state);
}

class GameState {
  const GameState({required this.public, required this.private});

  /// Rendered on the host screen; safe for every player to see.
  final Map<String, dynamic> public;

  /// Per-player secrets keyed by playerId. Each joiner only ever receives
  /// their own entry. NEVER copy any of this into [public].
  final Map<String, Map<String, dynamic>> private;
}

class GameAction {
  const GameAction({
    required this.playerId,
    required this.type,
    required this.payload,
    required this.ts,
  });

  final String playerId;
  final String type;
  final Map<String, dynamic> payload;
  final int ts;
}

class PlayerInfo {
  const PlayerInfo({
    required this.id,
    required this.name,
    required this.avatar,
    required this.isHost,
  });

  final String id;
  final String name;
  final String avatar;
  final bool isHost;
}
