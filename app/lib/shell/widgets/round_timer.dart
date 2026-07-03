import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../theme/tokens.dart';

/// Shared countdown for timed phases. Starts immediately on mount, ticks
/// once per second, fires [onFinished] exactly once.
class RoundTimer extends StatefulWidget {
  const RoundTimer({
    super.key,
    required this.duration,
    required this.ramp,
    this.onFinished,
  });

  final Duration duration;
  final GameRamp ramp;
  final VoidCallback? onFinished;

  @override
  State<RoundTimer> createState() => _RoundTimerState();
}

class _RoundTimerState extends State<RoundTimer> {
  late int _secondsLeft;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _secondsLeft = widget.duration.inSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _secondsLeft -= 1);
      if (_secondsLeft <= 0) {
        _timer?.cancel();
        widget.onFinished?.call();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.duration.inSeconds;
    return Column(
      children: [
        LinearProgressIndicator(
          value: total == 0 ? 0 : _secondsLeft / total,
          minHeight: 10,
          borderRadius: BorderRadius.circular(5),
          color: widget.ramp.primary,
          backgroundColor: widget.ramp.dim,
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.secondsShort(_secondsLeft),
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }
}
