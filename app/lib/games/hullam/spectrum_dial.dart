import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/tokens.dart';

/// The Hullámhossz centerpiece: a semicircular dial over a 0–100 spectrum.
///
/// Interactive when [onChanged] is set (drag anywhere on the arc). Passing a
/// [revealTarget] plays the reveal: the scoring bands bloom around the target
/// while a second needle sweeps from the guess onto it (< 1.2 s, no sound —
/// bars are loud).
class SpectrumDial extends StatefulWidget {
  const SpectrumDial({
    super.key,
    required this.value,
    required this.ramp,
    this.onChanged,
    this.revealTarget,
    this.leftLabel = '',
    this.rightLabel = '',
  });

  /// Needle position, 0 (left) – 100 (right).
  final int value;
  final GameRamp ramp;
  final ValueChanged<int>? onChanged;
  final int? revealTarget;
  final String leftLabel;
  final String rightLabel;

  @override
  State<SpectrumDial> createState() => _SpectrumDialState();
}

class _SpectrumDialState extends State<SpectrumDial>
    with SingleTickerProviderStateMixin {
  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  int _lastHapticNotch = -1;

  @override
  void initState() {
    super.initState();
    if (widget.revealTarget != null) _reveal.forward();
  }

  @override
  void didUpdateWidget(SpectrumDial old) {
    super.didUpdateWidget(old);
    if (widget.revealTarget != null && old.revealTarget == null) {
      _reveal.forward(from: 0);
    } else if (widget.revealTarget == null && old.revealTarget != null) {
      _reveal.reset();
    }
  }

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  void _handleDrag(Offset local, Size size) {
    final onChanged = widget.onChanged;
    if (onChanged == null) return;

    final center = Offset(size.width / 2, size.height);
    final d = local - center;
    int value;
    if (d.dy >= 0) {
      value = d.dx < 0 ? 0 : 100;
    } else {
      final t = (atan2(d.dy, d.dx) + pi) / pi; // (−π,0) → 0..1
      value = (t * 100).round().clamp(0, 100);
    }
    if (value == widget.value) return;

    final notch = value ~/ 5;
    if (notch != _lastHapticNotch) {
      _lastHapticNotch = notch;
      HapticFeedback.selectionClick();
    }
    onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AspectRatio(
          aspectRatio: 1.9,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = constraints.biggest;
              return GestureDetector(
                onPanDown: (d) => _handleDrag(d.localPosition, size),
                onPanUpdate: (d) => _handleDrag(d.localPosition, size),
                child: AnimatedBuilder(
                  animation: _reveal,
                  builder: (context, _) => CustomPaint(
                    size: size,
                    painter: _DialPainter(
                      value: widget.value,
                      ramp: widget.ramp,
                      target: widget.revealTarget,
                      bloom: Curves.easeOutCubic.transform(_reveal.value),
                      sweep: Curves.easeInOutCubic.transform(_reveal.value),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text('◀ ${widget.leftLabel}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: KonfettiTokens.textPrimary)),
            ),
            Expanded(
              child: Text('${widget.rightLabel} ▶',
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: KonfettiTokens.textPrimary)),
            ),
          ],
        ),
      ],
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.value,
    required this.ramp,
    required this.target,
    required this.bloom,
    required this.sweep,
  });

  final int value;
  final GameRamp ramp;
  final int? target;

  /// 0–1: opacity/size of the scoring bands during the reveal.
  final double bloom;

  /// 0–1: progress of the target needle sweeping from the guess.
  final double sweep;

  static const _trackWidth = 20.0;

  double _angleOf(num v) => pi + (v / 100) * pi;

  Offset _pointAt(Offset center, double radius, double angle) =>
      center + Offset(cos(angle), sin(angle)) * radius;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = min(size.width / 2, size.height) - _trackWidth;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Track.
    canvas.drawArc(
      rect,
      pi,
      pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _trackWidth
        ..strokeCap = StrokeCap.round
        ..color = KonfettiTokens.surfaceRaised,
    );

    // Ticks every 10 units.
    final tickPaint = Paint()
      ..strokeWidth = 2
      ..color = KonfettiTokens.outline;
    for (var v = 0; v <= 100; v += 10) {
      final a = _angleOf(v);
      canvas.drawLine(
        _pointAt(center, radius - _trackWidth / 2 - 4, a),
        _pointAt(center, radius - _trackWidth / 2 - 12, a),
        tickPaint,
      );
    }

    // Reveal bands bloom around the target: ±25 → 2, ±15 → 3, ±5 → 4 points.
    final t = target;
    if (t != null && bloom > 0) {
      for (final (halfWidth, opacity) in [(25, 0.30), (15, 0.55), (5, 1.0)]) {
        final from = max(0, t - halfWidth);
        final to = min(100, t + halfWidth);
        canvas.drawArc(
          rect,
          _angleOf(from),
          _angleOf(to) - _angleOf(from),
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = _trackWidth
            ..strokeCap = StrokeCap.butt
            ..color = ramp.primary.withValues(alpha: opacity * bloom),
        );
      }
    }

    // Guess needle.
    _drawNeedle(canvas, center, radius, _angleOf(value),
        color: KonfettiTokens.textPrimary, width: 4);

    // Target needle sweeps in from the guess position.
    if (t != null) {
      final a = _angleOf(value + (t - value) * sweep);
      _drawNeedle(canvas, center, radius, a, color: ramp.primary, width: 6);
    }

    // Hub.
    canvas.drawCircle(center, 10, Paint()..color = KonfettiTokens.outline);
  }

  void _drawNeedle(
    Canvas canvas,
    Offset center,
    double radius,
    double angle, {
    required Color color,
    required double width,
  }) {
    canvas.drawLine(
      center,
      _pointAt(center, radius - _trackWidth / 2 - 6, angle),
      Paint()
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.value != value ||
      old.target != target ||
      old.bloom != bloom ||
      old.sweep != sweep;
}
