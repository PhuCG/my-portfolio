import 'dart:async';

import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../core/motion.dart';
import '../../core/theme/tokens.dart';

/// Fade-in + slide-up 18px over 700 ms, once, when 8% of the child is in the
/// viewport (HANDOFF §6). Shows immediately with reduced motion. Safety net:
/// after 1.2 s on screen without having been revealed, it shows anyway.
class Reveal extends StatefulWidget {
  const Reveal({super.key, required this.child, this.delay = Duration.zero});

  final Widget child;

  /// Optional stagger for items in a row.
  final Duration delay;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> {
  static int _seq = 0;
  late final Key _key = ValueKey('reveal-${_seq++}');
  bool _shown = false;
  Timer? _timer;
  Timer? _safety;

  @override
  void initState() {
    super.initState();
    // Safety net: never leave content hidden.
    _safety = Timer(const Duration(milliseconds: 1200), () {
      if (!mounted || _shown) return;
      final box = context.findRenderObject() as RenderBox?;
      if (box == null || !box.attached) return;
      final top = box.localToGlobal(Offset.zero).dy;
      final h = MediaQuery.sizeOf(context).height;
      if (top < h && top + box.size.height > 0) _show();
    });
  }

  void _show() {
    if (_shown) return;
    _timer?.cancel();
    if (widget.delay == Duration.zero) {
      if (mounted) setState(() => _shown = true);
    } else {
      _timer = Timer(widget.delay, () {
        if (mounted) setState(() => _shown = true);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _safety?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (reducedMotion(context)) return widget.child;
    return VisibilityDetector(
      key: _key,
      onVisibilityChanged: (info) {
        if (info.visibleFraction >= 0.08) _show();
      },
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: _shown ? 1 : 0),
        duration: Motion.reveal,
        curve: Curves.easeOutCubic,
        builder: (_, t, c) => Opacity(
          opacity: t,
          // Screen readers must reach content that has not faded in yet.
          alwaysIncludeSemantics: true,
          child: Transform.translate(offset: Offset(0, 18 * (1 - t)), child: c),
        ),
        child: widget.child,
      ),
    );
  }
}
