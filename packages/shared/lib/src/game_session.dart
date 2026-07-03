import 'party_game.dart';

/// The only surface game UI code may talk to. Three implementations:
///
/// * `PassAndPlaySession` — local, single phone, no network.
/// * `HostSession`        — the host phone: owns the reducer, syncs to RTDB.
/// * `JoinerSession`      — web client: read-only public summary + own
///                          private state, can only submit actions.
///
/// Game modules must behave identically on all three. Reconnect, presence
/// and retry live BELOW this interface — never inside a game module.
abstract class GameSession {
  String get roomCode; // "LOCAL" for pass-and-play
  String get selfPlayerId;
  bool get isHost;

  Stream<List<PlayerInfo>> get players;

  /// Public state as rendered on the host / summarized on joiners.
  Stream<Map<String, dynamic>> get publicState;

  /// Only the caller's own private slice. On the host this is the host
  /// player's slice; the full private map never crosses this interface
  /// on joiner devices.
  Stream<Map<String, dynamic>> get privateState;

  /// Submit an action. Host applies it via the reducer immediately;
  /// joiners push to `actions/` and the host resolves it. Completes when
  /// accepted for processing (not when resolved).
  Future<void> submit(String type, Map<String, dynamic> payload);

  /// Host only: start the game (deals via logic.setup or server function).
  Future<void> start();

  /// Host only: start a new round keeping the same room and players.
  Future<void> rematch();

  Future<void> leave();

  /// Connection status of this client, for the reconnect badge.
  Stream<SessionConnection> get connection;
}

enum SessionConnection { connected, reconnecting, lost }

/// Pass-and-play helper contract: games with secret info render private
/// screens behind a "hand the phone to `<name>`" gate. The shell provides the
/// widget; games only declare that a phase needs gating.
abstract class PrivateRevealPolicy {
  /// Player ids that must privately view something in the current phase,
  /// in hand-over order. Empty = no gating needed.
  List<String> pendingReveals(Map<String, dynamic> publicState);
}
