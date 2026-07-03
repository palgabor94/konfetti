import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:konfetti_shared/konfetti_shared.dart';

import '../../l10n/l10n.dart';
import '../../session/providers.dart';
import '../../shell/widgets/round_timer.dart';
import '../../theme/tokens.dart';

const _tapSeconds = 5;

/// Demo game module UI. Talks ONLY to the session streams + submit — it must
/// not know which session implementation is behind them.
class DemoGameScreen extends ConsumerWidget {
  const DemoGameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeGameProvider);
    if (active == null) return const SizedBox.shrink();

    final public = ref.watch(publicStateProvider).value ?? const {};
    final private = ref.watch(privateStateProvider).value ?? const {};
    final ramp = KonfettiTokens.rampFor('demo');

    return switch (public['phase']) {
      DemoLogic.phaseReveal => _RevealView(
          emoji: private['secretEmoji'] as String? ?? '❓',
          ramp: ramp,
          onAck: () => active.session.submit(DemoLogic.actionAckReveal, {}),
        ),
      DemoLogic.phasePlay => _TapFrenzyView(
          key: ValueKey(active.session.selfPlayerId),
          playerName:
              active.playerById(active.session.selfPlayerId).name,
          ramp: ramp,
          onDone: (count) => active.session
              .submit(DemoLogic.actionSubmitTaps, {'count': count}),
        ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

class _RevealView extends StatelessWidget {
  const _RevealView({
    required this.emoji,
    required this.ramp,
    required this.onAck,
  });

  final String emoji;
  final GameRamp ramp;
  final VoidCallback onAck;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: KonfettiTokens.screenPadding,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.demoSecretTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 24),
          Text(emoji,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 96)),
          const SizedBox(height: 24),
          Text(l10n.demoSecretHint,
              textAlign: TextAlign.center,
              style: const TextStyle(color: KonfettiTokens.textSecondary)),
          const SizedBox(height: 32),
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

class _TapFrenzyView extends StatefulWidget {
  const _TapFrenzyView({
    super.key,
    required this.playerName,
    required this.ramp,
    required this.onDone,
  });

  final String playerName;
  final GameRamp ramp;
  final ValueChanged<int> onDone;

  @override
  State<_TapFrenzyView> createState() => _TapFrenzyViewState();
}

class _TapFrenzyViewState extends State<_TapFrenzyView> {
  bool _running = false;
  bool _submitted = false;
  int _count = 0;

  void _finish() {
    if (_submitted) return;
    _submitted = true;
    widget.onDone(_count);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (!_running) {
      return Padding(
        padding: KonfettiTokens.screenPadding,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.demoGetReady(widget.playerName),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            Text(l10n.demoTapExplainer(_tapSeconds),
                textAlign: TextAlign.center,
                style: const TextStyle(color: KonfettiTokens.textSecondary)),
            const SizedBox(height: 32),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: widget.ramp.primary,
                foregroundColor: widget.ramp.onPrimary,
              ),
              onPressed: () => setState(() => _running = true),
              child: Text(l10n.demoStartTapping),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: KonfettiTokens.screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RoundTimer(
            duration: const Duration(seconds: _tapSeconds),
            ramp: widget.ramp,
            onFinished: _finish,
          ),
          const SizedBox(height: 24),
          Text(l10n.demoTapCount(_count),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 24),
          Expanded(
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: widget.ramp.primary,
                foregroundColor: widget.ramp.onPrimary,
                textStyle: const TextStyle(
                    fontSize: 32, fontWeight: FontWeight.w900),
              ),
              onPressed: _submitted
                  ? null
                  : () => setState(() => _count += 1),
              child: Text(l10n.demoTapButton),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
