import 'package:flutter/material.dart';
import 'package:konfetti_shared/konfetti_shared.dart';

import '../../theme/tokens.dart';

/// Shared end-of-round scoreboard: players sorted by score, winners marked.
class Scoreboard extends StatelessWidget {
  const Scoreboard({
    super.key,
    required this.players,
    required this.scores,
    required this.winnerIds,
    required this.ramp,
  });

  final List<PlayerInfo> players;
  final Map<String, int> scores;
  final Set<String> winnerIds;
  final GameRamp ramp;

  @override
  Widget build(BuildContext context) {
    final sorted = [...players]
      ..sort((a, b) => (scores[b.id] ?? 0).compareTo(scores[a.id] ?? 0));

    return Column(
      children: [
        for (final p in sorted)
          Card(
            color: winnerIds.contains(p.id)
                ? ramp.dim
                : KonfettiTokens.surface,
            child: ListTile(
              leading: Text(p.avatar, style: const TextStyle(fontSize: 28)),
              title: Text(
                p.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (winnerIds.contains(p.id))
                    const Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: Text('🏆', style: TextStyle(fontSize: 22)),
                    ),
                  Text(
                    '${scores[p.id] ?? 0}',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(color: ramp.primary),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
