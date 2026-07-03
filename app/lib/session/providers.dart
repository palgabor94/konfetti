import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:konfetti_shared/konfetti_shared.dart';

import '../games/registry.dart';

/// The game currently being played on this device, if any.
class ActiveGame {
  const ActiveGame({
    required this.module,
    required this.session,
    required this.players,
  });

  final GameModule module;
  final PassAndPlaySession session;
  final List<PlayerInfo> players;

  PlayerInfo playerById(String id) => players.firstWhere((p) => p.id == id);
}

class ActiveGameNotifier extends Notifier<ActiveGame?> {
  @override
  ActiveGame? build() => null;

  Future<void> startPassAndPlay({
    required GameModule module,
    required List<PlayerInfo> players,
  }) async {
    await state?.session.leave();
    final session = PassAndPlaySession(game: module.game, players: players);
    await session.start();
    state = ActiveGame(module: module, session: session, players: players);
  }

  Future<void> end() async {
    final old = state;
    state = null;
    await old?.session.leave();
  }
}

final activeGameProvider =
    NotifierProvider<ActiveGameNotifier, ActiveGame?>(ActiveGameNotifier.new);

final publicStateProvider = StreamProvider<Map<String, dynamic>>((ref) {
  final active = ref.watch(activeGameProvider);
  return active?.session.publicState ?? const Stream.empty();
});

final privateStateProvider = StreamProvider<Map<String, dynamic>>((ref) {
  final active = ref.watch(activeGameProvider);
  return active?.session.privateState ?? const Stream.empty();
});
