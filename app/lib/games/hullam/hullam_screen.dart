import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:konfetti_shared/konfetti_shared.dart';

import '../../l10n/l10n.dart';
import '../../session/providers.dart';
import '../../theme/tokens.dart';
import 'spectrum_dial.dart';

/// Hullámhossz module UI. The dial is the product — everything else stays
/// out of its way.
class HullamGameScreen extends ConsumerWidget {
  const HullamGameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeGameProvider);
    if (active == null) return const SizedBox.shrink();

    final public = ref.watch(publicStateProvider).value ?? const {};
    final private = ref.watch(privateStateProvider).value ?? const {};
    final ramp = KonfettiTokens.rampFor('hullam');

    return switch (public['phase']) {
      HullamLogic.phaseClue => _ClueView(
          active: active, public: public, private: private, ramp: ramp),
      HullamLogic.phaseGuess =>
        _GuessView(active: active, public: public, ramp: ramp),
      HullamLogic.phaseScore =>
        _ScoreView(active: active, public: public, ramp: ramp),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

class _RoundHeader extends StatelessWidget {
  const _RoundHeader({required this.public});

  final Map<String, dynamic> public;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scores =
        (public['scores'] as Map<dynamic, dynamic>).cast<String, int>();
    final scoreText = public['mode'] == HullamLogic.modeTeams
        ? l10n.hullamTeamScores(scores['A'] ?? 0, scores['B'] ?? 0)
        : l10n.hullamCoopScore(scores['coop'] ?? 0);
    return Text(
      '${l10n.hullamRound(public['round'] as int? ?? 1)} · $scoreText',
      textAlign: TextAlign.center,
      style: const TextStyle(color: KonfettiTokens.textSecondary),
    );
  }
}

Map<String, String> _cardOf(Map<String, dynamic> public) =>
    (public['card'] as Map<dynamic, dynamic>).cast<String, String>();

/// Common scaffold for the three phase views: header, centered content and a
/// bottom CTA — scrollable so nothing ever pushes the button off-screen.
class _PhaseLayout extends StatelessWidget {
  const _PhaseLayout({
    required this.public,
    required this.children,
    required this.ramp,
    required this.buttonLabel,
    required this.onPressed,
  });

  final Map<String, dynamic> public;
  final List<Widget> children;
  final GameRamp ramp;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: KonfettiTokens.screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _RoundHeader(public: public),
          const SizedBox(height: 20),
          ...children,
          const SizedBox(height: 24),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ramp.primary,
              foregroundColor: ramp.onPrimary,
            ),
            onPressed: onPressed,
            child: Text(buttonLabel),
          ),
        ],
      ),
    );
  }
}

class _CenteredDial extends StatelessWidget {
  const _CenteredDial({required this.dial});

  final SpectrumDial dial;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: dial,
      ),
    );
  }
}

class _ClueView extends StatelessWidget {
  const _ClueView({
    required this.active,
    required this.public,
    required this.private,
    required this.ramp,
  });

  final ActiveGame active;
  final Map<String, dynamic> public;
  final Map<String, dynamic> private;
  final GameRamp ramp;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final card = _cardOf(public);
    final target = private['target'] as int? ?? 50;

    return _PhaseLayout(
      public: public,
      ramp: ramp,
      buttonLabel: l10n.hullamClueDone,
      onPressed: () => active.session.submit(HullamLogic.actionClueGiven, {}),
      children: [
        Text(l10n.hullamPsychicTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(color: ramp.primary)),
        const SizedBox(height: 16),
        _CenteredDial(
          dial: SpectrumDial(
            value: target,
            revealTarget: target,
            ramp: ramp,
            leftLabel: card['left'] ?? '',
            rightLabel: card['right'] ?? '',
          ),
        ),
        const SizedBox(height: 16),
        Text(l10n.hullamPsychicInstruction,
            textAlign: TextAlign.center,
            style: const TextStyle(color: KonfettiTokens.textSecondary)),
      ],
    );
  }
}

class _GuessView extends ConsumerWidget {
  const _GuessView({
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
    final card = _cardOf(public);
    final psychic = active.playerById(public['psychicId'] as String);

    return _PhaseLayout(
      public: public,
      ramp: ramp,
      buttonLabel: l10n.hullamLock,
      onPressed: () => active.session.submit(HullamLogic.actionLockGuess, {}),
      children: [
        Text(l10n.hullamGuessTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        _CenteredDial(
          dial: SpectrumDial(
            value: public['dialGuess'] as int? ?? 50,
            ramp: ramp,
            leftLabel: card['left'] ?? '',
            rightLabel: card['right'] ?? '',
            onChanged: (v) =>
                active.session.submit(HullamLogic.actionSetGuess, {'value': v}),
          ),
        ),
        const SizedBox(height: 16),
        Text(l10n.hullamGuessInstruction(psychic.name),
            textAlign: TextAlign.center,
            style: const TextStyle(color: KonfettiTokens.textSecondary)),
      ],
    );
  }
}

class _ScoreView extends StatelessWidget {
  const _ScoreView({
    required this.active,
    required this.public,
    required this.ramp,
  });

  final ActiveGame active;
  final Map<String, dynamic> public;
  final GameRamp ramp;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final card = _cardOf(public);
    final reveal = (public['reveal'] as Map<dynamic, dynamic>? ?? const {});
    final points = reveal['points'] as int? ?? 0;

    return _PhaseLayout(
      public: public,
      ramp: ramp,
      buttonLabel: l10n.hullamNextRound,
      onPressed: () => active.session.submit(HullamLogic.actionNextRound, {}),
      children: [
        Text(
          points == 0 ? l10n.hullamNoPoints : l10n.hullamPoints(points),
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(color: ramp.primary),
        ),
        const SizedBox(height: 16),
        _CenteredDial(
          dial: SpectrumDial(
            value: public['dialGuess'] as int? ?? 50,
            revealTarget: reveal['target'] as int?,
            ramp: ramp,
            leftLabel: card['left'] ?? '',
            rightLabel: card['right'] ?? '',
          ),
        ),
      ],
    );
  }
}

/// Results header: final team/co-op totals above the shared scoreboard.
class HullamResultsHeader extends ConsumerWidget {
  const HullamResultsHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final public = ref.watch(publicStateProvider).value ?? const {};
    final results = public['results'] as Map<dynamic, dynamic>?;
    if (results == null) return const SizedBox.shrink();

    final l10n = context.l10n;
    final teamScores =
        (results['teamScores'] as Map<dynamic, dynamic>).cast<String, int>();
    final text = results['mode'] == HullamLogic.modeTeams
        ? l10n.hullamTeamScores(teamScores['A'] ?? 0, teamScores['B'] ?? 0)
        : l10n.hullamCoopScore(teamScores['coop'] ?? 0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(text, textAlign: TextAlign.center),
    );
  }
}
