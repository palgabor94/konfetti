import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'games/registry.dart';
import 'session/providers.dart';
import 'shell/screens/game_picker_screen.dart';
import 'shell/screens/game_play_screen.dart';
import 'shell/screens/player_setup_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final hasGame = ref.read(activeGameProvider) != null;
      if (state.matchedLocation == '/play' && !hasGame) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const GamePickerScreen(),
      ),
      GoRoute(
        path: '/setup/:gameId',
        redirect: (context, state) =>
            moduleById(state.pathParameters['gameId'] ?? '') == null
                ? '/'
                : null,
        builder: (context, state) => PlayerSetupScreen(
          module: moduleById(state.pathParameters['gameId']!)!,
        ),
      ),
      GoRoute(
        path: '/play',
        builder: (context, state) => const GamePlayScreen(),
      ),
    ],
  );
});
