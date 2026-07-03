import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:konfetti_shared/konfetti_shared.dart';

import '../../l10n/l10n.dart';
import '../../session/providers.dart';
import '../../shell/widgets/round_timer.dart';
import '../../theme/tokens.dart';

/// Kém a csapatban module UI. Table screen is deliberately minimal —
/// the game happens between people; the phone is a prop.
class KemGameScreen extends ConsumerWidget {
  const KemGameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeGameProvider);
    if (active == null) return const SizedBox.shrink();

    final public = ref.watch(publicStateProvider).value ?? const {};
    final private = ref.watch(privateStateProvider).value ?? const {};
    final ramp = KonfettiTokens.rampFor('kem');

    return switch (public['phase']) {
      KemLogic.phaseDealing => _CardView(
          private: private,
          ramp: ramp,
          onAck: () => active.session.submit(KemLogic.actionAckDeal, {}),
        ),
      KemLogic.phaseQuestioning =>
        _QuestioningView(active: active, public: public, ramp: ramp),
      KemLogic.phaseVoting =>
        _VoteView(active: active, public: public, ramp: ramp),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

/// Role card. CRITICAL: spy and non-spy layouts must be pixel-identical
/// (same slots, same colors) so nothing can be read off a glance or a
/// shoulder-surf — only the strings differ.
class _CardView extends StatelessWidget {
  const _CardView({
    required this.private,
    required this.ramp,
    required this.onAck,
  });

  final Map<String, dynamic> private;
  final GameRamp ramp;
  final VoidCallback onAck;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isSpy = private['isSpy'] == true;
    final location =
        isSpy ? l10n.kemHiddenLocation : (private['locationName'] as String? ?? '');
    final role = isSpy ? l10n.kemSpyRole : (private['role'] as String? ?? '');
    final hint = isSpy ? l10n.kemSpyHint : l10n.kemNonSpyHint;

    return Padding(
      padding: KonfettiTokens.screenPadding,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            color: ramp.dim,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(l10n.kemLocationLabel,
                      style: const TextStyle(
                          color: KonfettiTokens.textSecondary)),
                  const SizedBox(height: 4),
                  Text(location,
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(color: ramp.primary)),
                  const SizedBox(height: 20),
                  Text(l10n.kemRoleLabel,
                      style: const TextStyle(
                          color: KonfettiTokens.textSecondary)),
                  const SizedBox(height: 4),
                  Text(role,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 64,
            child: Text(hint,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(color: KonfettiTokens.textSecondary)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ramp.primary,
              foregroundColor: ramp.onPrimary,
            ),
            onPressed: onAck,
            child: Text(l10n.gotIt),
          ),
        ],
      ),
    );
  }
}

class _QuestioningView extends ConsumerWidget {
  const _QuestioningView({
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
    final askerId = public['askerId'] as String?;
    final targetId = public['targetId'] as String?;
    final asker = askerId == null ? null : active.playerById(askerId);
    final target = targetId == null ? null : active.playerById(targetId);

    return Padding(
      padding: KonfettiTokens.screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RoundTimer(
            duration:
                Duration(seconds: public['timerSeconds'] as int? ?? 480),
            ramp: ramp,
            onFinished: () =>
                active.session.submit(KemLogic.actionCallVote, {}),
          ),
          const SizedBox(height: 24),
          Text(
            asker == null
                ? ''
                : target == null
                    ? l10n.kemAsksNobody(asker.name)
                    : l10n.kemAsksPair(asker.name, target.name),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(l10n.kemPickTarget,
              textAlign: TextAlign.center,
              style: const TextStyle(color: KonfettiTokens.textSecondary)),
          const SizedBox(height: 12),
          Expanded(
            child: Center(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final p in active.players)
                    ActionChip(
                      avatar: Text(p.avatar),
                      label: Text(p.name),
                      backgroundColor: p.id == targetId
                          ? ramp.dim
                          : KonfettiTokens.surface,
                      onPressed: () => active.session.submit(
                        KemLogic.actionNextAsker,
                        {
                          'askerId': targetId ?? askerId,
                          'targetId': p.id,
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (active.passAndPlay != null)
            TextButton(
              onPressed: () => _spyGuessFlow(context),
              child: Text(l10n.kemSpyGuessButton,
                  style: const TextStyle(color: KonfettiTokens.textSecondary)),
            ),
          const SizedBox(height: 8),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ramp.primary,
              foregroundColor: ramp.onPrimary,
            ),
            onPressed: () =>
                active.session.submit(KemLogic.actionCallVote, {}),
            child: Text(l10n.kemCallVote),
          ),
        ],
      ),
    );
  }

  /// Pass-and-play spy guess: announcing the guess reveals the spy anyway
  /// (as in the original game), so grabbing the shared phone is fine.
  Future<void> _spyGuessFlow(BuildContext context) async {
    final l10n = context.l10n;

    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l10n.kemSpyGuessWarning),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.kemSpyGuessButton)),
        ],
      ),
    );
    if (sure != true || !context.mounted) return;

    final who = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l10n.kemWhoAreYou),
        children: [
          for (final p in active.players)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, p.id),
              child: Row(children: [
                Text(p.avatar, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 12),
                Text(p.name),
              ]),
            ),
        ],
      ),
    );
    if (who == null || !context.mounted) return;

    final catalog = (public['locationsCatalog'] as List<dynamic>)
        .cast<Map<dynamic, dynamic>>();
    final locationId = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l10n.kemPickLocation),
        children: [
          for (final loc in catalog)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, loc['id'] as String),
              child: Text(loc['name'] as String),
            ),
        ],
      ),
    );
    if (locationId == null) return;

    // The reducer validates that [who] really is the spy; a wrong claimant's
    // action is simply ignored.
    active.passAndPlay?.setActivePlayer(who);
    await active.session
        .submit(KemLogic.actionSpyGuess, {'locationId': locationId});
  }
}

class _VoteView extends ConsumerWidget {
  const _VoteView({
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
    final selfId = active.session.selfPlayerId;

    return Padding(
      padding: KonfettiTokens.screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          Text(l10n.kemVoteTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 20),
          Expanded(
            child: ListView(
              children: [
                for (final p in active.players)
                  if (p.id != selfId)
                    Card(
                      child: ListTile(
                        leading: Text(p.avatar,
                            style: const TextStyle(fontSize: 26)),
                        title: Text(p.name),
                        onTap: () => active.session.submit(
                            KemLogic.actionVote, {'suspectId': p.id}),
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Reveal header above the shared scoreboard.
class KemResultsHeader extends ConsumerWidget {
  const KemResultsHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeGameProvider);
    final public = ref.watch(publicStateProvider).value ?? const {};
    final results = public['results'] as Map<dynamic, dynamic>?;
    if (active == null || results == null) return const SizedBox.shrink();

    final l10n = context.l10n;
    final ramp = KonfettiTokens.rampFor('kem');
    final spy = active.playerById(results['spyId'] as String);
    final spyWon = results['spyWon'] == true;

    return Column(
      children: [
        Text(spyWon ? l10n.kemSpyWon : l10n.kemSpyCaught,
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(color: ramp.primary)),
        const SizedBox(height: 8),
        Text(
          '${l10n.kemSpyWas('${spy.avatar} ${spy.name}')}\n'
          '${l10n.kemLocationWas(results['locationName'] as String? ?? '')}',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
