import 'dart:async';

import '../app_config.dart';
import '../game_session.dart';
import '../party_game.dart';

/// Local, single-phone [GameSession]. No network, no auth: the whole group
/// shares one device, so "self" is whoever currently holds the phone — the
/// shell rotates it via [setActivePlayer] (e.g. from the PrivateRevealGate).
///
/// Game modules must not notice any difference between this and the
/// networked sessions; they read [selfPlayerId], render that player's view
/// and call [submit]. The reducer stays the only rule authority.
class PassAndPlaySession implements GameSession {
  PassAndPlaySession({
    required this.game,
    required List<PlayerInfo> players,
    Map<String, dynamic> content = const {},
    int? seed,
  })  : assert(players.isNotEmpty),
        _allPlayers = List.unmodifiable(players),
        _content = content,
        _seed = seed ?? DateTime.now().millisecondsSinceEpoch {
    _activePlayerId = _allPlayers.first.id;
    _players.add(_allPlayers);
    _public.add(const {});
    _private.add(const {});
    _connection.add(SessionConnection.connected);
  }

  final PartyGame game;
  final List<PlayerInfo> _allPlayers;
  final Map<String, dynamic> _content;
  int _seed;

  GameState? _state;
  late String _activePlayerId;

  final _players = _Value<List<PlayerInfo>>();
  final _public = _Value<Map<String, dynamic>>();
  final _private = _Value<Map<String, dynamic>>();
  final _connection = _Value<SessionConnection>();

  @override
  String get roomCode => AppConfig.localRoomCode;

  @override
  String get selfPlayerId => _activePlayerId;

  @override
  bool get isHost => true;

  @override
  Stream<List<PlayerInfo>> get players => _players.stream;

  @override
  Stream<Map<String, dynamic>> get publicState => _public.stream;

  @override
  Stream<Map<String, dynamic>> get privateState => _private.stream;

  @override
  Stream<SessionConnection> get connection => _connection.stream;

  /// Current public snapshot, for synchronous shell decisions (reveal gate).
  Map<String, dynamic> get publicSnapshot => _public.value ?? const {};

  /// Hand the phone to [playerId]: subsequent [submit]s act as them and
  /// [privateState] switches to their slice. Shell-only API — game modules
  /// never see the concrete session type.
  void setActivePlayer(String playerId) {
    assert(_allPlayers.any((p) => p.id == playerId));
    _activePlayerId = playerId;
    _emitPrivate();
  }

  /// Private slice of an arbitrary player, for the PrivateRevealGate.
  Map<String, dynamic> privateFor(String playerId) =>
      _state?.private[playerId] ?? const {};

  @override
  Future<void> start() async {
    _apply(game.logic.setup(
      players: _allPlayers,
      content: _content,
      seed: _seed,
    ));
  }

  @override
  Future<void> rematch() async {
    _seed += 1;
    await start();
  }

  @override
  Future<void> submit(String type, Map<String, dynamic> payload) async {
    final state = _state;
    if (state == null) {
      throw StateError('submit() before start()');
    }
    _apply(game.logic.reduce(
      state,
      GameAction(
        playerId: _activePlayerId,
        type: type,
        payload: payload,
        ts: DateTime.now().millisecondsSinceEpoch,
      ),
    ));
  }

  @override
  Future<void> leave() async {
    await _players.close();
    await _public.close();
    await _private.close();
    await _connection.close();
  }

  void _apply(GameState next) {
    _state = next;
    _public.add(next.public);
    _emitPrivate();
  }

  void _emitPrivate() {
    _private.add(privateFor(_activePlayerId));
  }
}

/// Broadcast stream that replays its latest value to new listeners.
class _Value<T> {
  T? value;
  final _controller = StreamController<T>.broadcast(sync: true);

  Stream<T> get stream => Stream<T>.multi((emitter) {
        final current = value;
        if (current != null) emitter.add(current);
        final sub = _controller.stream.listen(
          emitter.add,
          onError: emitter.addError,
          onDone: emitter.close,
        );
        emitter.onCancel = sub.cancel;
      });

  void add(T next) {
    value = next;
    if (!_controller.isClosed) _controller.add(next);
  }

  Future<void> close() => _controller.close();
}
