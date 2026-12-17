import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/theme/tokens.dart';

/// Hover + focus aware tappable. Draws the 2px focus ring offset by 3px
/// (HANDOFF §6) and reports hover to [builder].
class Interactive extends StatefulWidget {
  const Interactive({
    super.key,
    required this.builder,
    this.onTap,
    this.radius = Layout.radiusPill,
    this.focusColor = C.accent,
    this.semanticLabel,
    this.isButton = true,
    this.cursor = SystemMouseCursors.click,
  });

  final Widget Function(BuildContext context, bool hovered) builder;
  final VoidCallback? onTap;
  final double radius;
  final Color focusColor;
  final String? semanticLabel;
  final bool isButton;
  final MouseCursor cursor;

  @override
  State<Interactive> createState() => _InteractiveState();
}

class _InteractiveState extends State<Interactive> {
  bool _hover = false;
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final child = FocusableActionDetector(
      enabled: widget.onTap != null,
      mouseCursor: widget.onTap != null ? widget.cursor : MouseCursor.defer,
      onShowHoverHighlight: (v) => setState(() => _hover = v),
      onShowFocusHighlight: (v) {
        setState(() => _focus = v);
        // Keyboard focus must never sit off-screen or under the header.
        if (v) {
          Scrollable.ensureVisible(
            context,
            alignment: .5,
            duration: const Duration(milliseconds: 200),
            curve: Motion.ease,
          );
        }
      },
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onTap?.call();
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: CustomPaint(
          foregroundPainter: _focus
              ? _FocusRingPainter(widget.focusColor, widget.radius)
              : null,
          child: widget.builder(context, _hover),
        ),
      ),
    );
    return Semantics(
      button: widget.isButton,
      link: !widget.isButton,
      label: widget.semanticLabel,
      child: child,
    );
  }
}

class _FocusRingPainter extends CustomPainter {
  _FocusRingPainter(this.color, this.radius);
  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(
      (Offset.zero & size).inflate(4),
      Radius.circular(radius + 4),
    );
    canvas.drawRRect(
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_FocusRingPainter old) =>
      old.color != color || old.radius != radius;
}

/// Translates its child up by [dy] while [lifted], unless reduced motion.
class Lift extends StatelessWidget {
  const Lift({
    super.key,
    required this.lifted,
    required this.child,
    this.dy = 4,
    this.duration = Motion.lift,
  });

  final bool lifted;
  final double dy;
  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final on = lifted && !reducedMotion(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: on ? -dy : 0),
      duration: duration,
      curve: Motion.ease,
      builder: (_, v, c) => Transform.translate(offset: Offset(0, v), child: c),
      child: child,
    );
  }
}

/// Reports whether the pointer is over [builder]'s area (e.g. a whole card),
/// without making it focusable.
class HoverRegion extends StatefulWidget {
  const HoverRegion({super.key, required this.builder});
  final Widget Function(BuildContext context, bool hovered) builder;

  @override
  State<HoverRegion> createState() => _HoverRegionState();
}

class _HoverRegionState extends State<HoverRegion> {
  bool _h = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
        onEnter: (_) => setState(() => _h = true),
        onExit: (_) => setState(() => _h = false),
        child: widget.builder(context, _h),
      );
}
