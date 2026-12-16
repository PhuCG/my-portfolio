import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/motion.dart';

/// Floats its child up and down by [amplitude] px (ease-in-out, alternate),
/// [period] per direction, starting at [phase] (0..1). Still with reduced
/// motion.
class FloatY extends StatefulWidget {
  const FloatY({
    super.key,
    required this.child,
    this.amplitude = 10,
    this.period = const Duration(seconds: 6),
    this.phase = 0,
  });

  final Widget child;
  final double amplitude;
  final Duration period;
  final double phase;

  @override
  State<FloatY> createState() => _FloatYState();
}

class _FloatYState extends State<FloatY> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.period,
    value: widget.phase,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reducedMotion(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (reducedMotion(context)) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      builder: (_, c) {
        final t = (1 - math.cos(_c.value * math.pi)) / 2; // ease-in-out
        return Transform.translate(
            offset: Offset(0, -widget.amplitude * t), child: c);
      },
      child: widget.child,
    );
  }
}
