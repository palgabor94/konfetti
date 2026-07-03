import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:konfetti_shared/konfetti_shared.dart';

import '../../l10n/l10n.dart';
import '../../session/providers.dart';
import '../../theme/tokens.dart';
import '../widgets/private_reveal_gate.dart';
import '../widgets/scoreboard.dart';

/// Shell around a running game. Owns everything that is NOT game-specific:
/// private-reveal gating, pass-and-play hand-over (via the `activePid`
/// public-state convention), and the end-of-round scoreboard.
class GamePlayScreen extends ConsumerWidget {
  const GamePlayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeGameProvider);
    if (active == null) return const SizedBox.shrink(); // router redirects

    final public = ref.watch(publicStateProvider).value ?? const {};
    final logic = active.module.game.logic;
    final ramp = KonfettiTokens.rampFor(active.module.id);

    return Scaffold(
      appBar: AppBar(title: Text(active.module.nameOf(context.l10n))),
      body: SafeArea(child: _body(context, ref, active, public, logic, ramp)),
    );
  }

  Widget _body(
    BuildContext context,
    WidgetRef ref,
    ActiveGame active,
    Map<String, dynamic> public,
    GameLogic logic,
    GameRamp ramp,
  ) {
    if (public.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (logic.isFinished(GameState(public: public, private: const {}))) {
      return _ResultsView(active: active, public: public, ramp: ramp);
    }

    final gameView = active.module.buildScreen(context);
    final session = active.passAndPlay;

    // Hand-over gating is a pass-and-play concern; on networked sessions
    // every player already looks at their own device.
    if (session != null) {
      // Secret-info gating declared by the game's reveal policy.
      final pending = logic is PrivateRevealPolicy
          // ignore: unnecessary_cast
          ? (logic as PrivateRevealPolicy).pendingReveals(public)
          : const <String>[];
      if (pending.isNotEmpty) {
        final player = active.playerById(pending.first);
        return PrivateRevealGate(
          key: const ValueKey('reveal-gate'),
          player: player,
          ramp: ramp,
          onOpened: () => session.setActivePlayer(player.id),
          child: gameView,
        );
      }

      // Turn hand-over: games publish `activePid` in public state; in
      // pass-and-play the shell walks the phone over to that player.
      final activePid = public['activePid'] as String?;
      if (activePid != null) {
        final player = active.playerById(activePid);
        return PrivateRevealGate(
          key: const ValueKey('turn-gate'),
          player: player,
          ramp: ramp,
          onOpened: () => session.setActivePlayer(player.id),
          child: gameView,
        );
      }
    }

    return gameView;
  }
}

class _ResultsView extends ConsumerWidget {
  const _ResultsView({
    required this.active,
    required this.public,
    required this.ramp,
  });

  final ActiveGame active;
  final Map<String, dynamic> public;
  final GameRamp ramp;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final results = (public['results'] as Map<dynamic, dynamic>? ?? const {});
    final scores = (results['scores'] as Map<dynamic, dynamic>? ?? const {})
        .cast<String, int>();
    final winnerIds = ((results['winnerIds'] as List<dynamic>? ?? const []))
        .cast<String>()
        .toSet();
    final winnerNames = [
      for (final p in active.players)
        if (winnerIds.contains(p.id)) p.name,
    ].join(', ');

    return ListView(
      padding: KonfettiTokens.screenPadding,
      children: [
        Text('🎉', textAlign: TextAlign.center, style: TextStyle(fontSize: 56)),
        const SizedBox(height: 8),
        Text(l10n.resultsTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium),
        if (active.module.buildResultsHeader != null) ...[
          const SizedBox(height: 12),
          active.module.buildResultsHeader!(context),
        ],
        if (winnerNames.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l10n.winnerLabel(winnerNames),
              textAlign: TextAlign.center,
              style: TextStyle(color: ramp.primary, fontSize: 18),
            ),
          ),
        const SizedBox(height: 20),
        Scoreboard(
          players: active.players,
          scores: scores,
          winnerIds: winnerIds,
          ramp: ramp,
        ),
        const SizedBox(height: 24),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: ramp.primary,
            foregroundColor: ramp.onPrimary,
          ),
          onPressed: () => active.session.rematch(),
          child: Text(l10n.playAgain),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () async {
            await ref.read(activeGameProvider.notifier).end();
            if (context.mounted) context.go('/');
          },
          child: Text(l10n.backToGames),
        ),
      ],
    );
  }
}
