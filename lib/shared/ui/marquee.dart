import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Endless horizontal ticker. Repeats [children] (spaced by [gap]) and moves
/// one full copy every [loop]. Set [reverse] to run left-to-right.
///
/// The caller decides about reduced motion: with reduced motion, don't use a
/// Marquee; lay the items out in a Wrap instead (HANDOFF §6).
class Marquee extends StatefulWidget {
  const Marquee({
    super.key,
    required this.children,
    required this.height,
    this.loop = const Duration(seconds: 60),
    this.gap = 40,
    this.reverse = false,
    this.paused = false,
    this.pauseOnHover = true,
    this.fadeEdges = true,
  });

  final List<Widget> children;
  final double height;
  final Duration loop;
  final double gap;
  final bool reverse;
  final bool paused;
  final bool pauseOnHover;
  final bool fadeEdges;

  @override
  State<Marquee> createState() => _MarqueeState();
}

class _MarqueeState extends State<Marquee> with SingleTickerProviderStateMixin {
  static const _copies = 4;
  final _copyKey = GlobalKey();
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  double _progress = 0; // 0..1 of one copy
  double _copyWidth = 0;
  bool _hover = false;

  bool get _running => !widget.paused && !(widget.pauseOnHover && _hover);

  @override
  void initState() {
    super.initState();
    _ticker.start();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    final box = _copyKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize && box.size.width != _copyWidth) {
      setState(() => _copyWidth = box.size.width);
    }
  }

  void _tick(Duration now) {
    // Cap the step: after the ticker was muted off screen, `now` jumps.
    var dt = now - _last;
    _last = now;
    if (dt > const Duration(milliseconds: 100)) {
      dt = const Duration(milliseconds: 16);
    }
    if (!_running || _copyWidth == 0) return;
    setState(() {
      _progress = (_progress +
              dt.inMicroseconds / widget.loop.inMicroseconds) %
          1.0;
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  Widget _copy({Key? key}) => Row(
        key: key,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final c in widget.children) ...[
            c,
            SizedBox(width: widget.gap),
          ],
        ],
      );

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    final dx = widget.reverse
        ? -_copyWidth * (1 - _progress)
        : -_copyWidth * _progress;
    Widget strip = SizedBox(
      height: widget.height,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.centerLeft,
          minWidth: 0,
          maxWidth: double.infinity,
          child: Transform.translate(
            offset: Offset(dx, 0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _copy(key: _copyKey),
                for (var i = 1; i < _copies; i++)
                  ExcludeSemantics(child: _copy()),
              ],
            ),
          ),
        ),
      ),
    );
    if (widget.fadeEdges) {
      strip = ShaderMask(
        shaderCallback: (r) => const LinearGradient(
          colors: [
            Color(0x00000000),
            Color(0xFF000000),
            Color(0xFF000000),
            Color(0x00000000)
          ],
          stops: [0, .08, .92, 1],
        ).createShader(r),
        blendMode: BlendMode.dstIn,
        child: strip,
      );
    }
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: strip,
    );
  }
}
