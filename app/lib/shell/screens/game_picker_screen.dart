import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:konfetti_shared/konfetti_shared.dart';

import '../../games/registry.dart';
import '../../l10n/l10n.dart';
import '../../theme/tokens.dart';

class GamePickerScreen extends ConsumerWidget {
  const GamePickerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final games = ref.watch(visibleGamesProvider);
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(AppConfig.appName)),
      body: ListView(
        padding: KonfettiTokens.screenPadding,
        children: [
          Text(l10n.gamesTitle,
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          for (final module in games) _GameCard(module: module),
        ],
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({required this.module});

  final GameModule module;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ramp = KonfettiTokens.rampFor(module.id);
    final game = module.game;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(KonfettiTokens.radiusCard),
        onTap: () => context.go('/setup/${module.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ramp.dim,
                  borderRadius: BorderRadius.circular(16),
                ),
                child:
                    Text(module.emoji, style: const TextStyle(fontSize: 28)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(module.nameOf(l10n),
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(module.taglineOf(l10n),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: KonfettiTokens.textSecondary)),
                    const SizedBox(height: 4),
                    Text(
                      l10n.gameMeta(game.minPlayers, game.maxPlayers,
                          game.typicalMinutes),
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: ramp.primary),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right,
                  color: KonfettiTokens.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
