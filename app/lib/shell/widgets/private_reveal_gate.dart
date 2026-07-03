import 'package:flutter/material.dart';
import 'package:konfetti_shared/konfetti_shared.dart';

import '../../l10n/l10n.dart';
import '../../theme/tokens.dart';

/// Pass-and-play hand-over interstitial: blocks the screen with
/// "pass the phone to `<name>`" until that player confirms they have it,
/// then shows [child] (the game module's view for that player).
///
/// Re-locks automatically whenever [player] changes. Game modules never
/// build this themselves — the shell wraps them based on
/// [PrivateRevealPolicy] / the `activePid` public-state convention.
class PrivateRevealGate extends StatefulWidget {
  const PrivateRevealGate({
    super.key,
    required this.player,
    required this.ramp,
    required this.onOpened,
    required this.child,
  });

  final PlayerInfo player;
  final GameRamp ramp;

  /// Called when the player takes the phone; the shell uses this to point
  /// the session's active player at them before [child] renders.
  final VoidCallback onOpened;

  final Widget child;

  @override
  State<PrivateRevealGate> createState() => _PrivateRevealGateState();
}

class _PrivateRevealGateState extends State<PrivateRevealGate> {
  String? _openForPlayerId;

  bool get _isOpen => _openForPlayerId == widget.player.id;

  void _open() {
    setState(() => _openForPlayerId = widget.player.id);
    widget.onOpened();
  }

  @override
  Widget build(BuildContext context) {
    if (_isOpen) return widget.child;

    final l10n = context.l10n;
    return Padding(
      padding: KonfettiTokens.screenPadding,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.player.avatar,
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 72)),
          const SizedBox(height: 16),
          Text(
            l10n.passPhoneTo(widget.player.name),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 32),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: widget.ramp.primary,
              foregroundColor: widget.ramp.onPrimary,
            ),
            onPressed: _open,
            child: Text(l10n.revealButton),
          ),
        ],
      ),
    );
  }
}
