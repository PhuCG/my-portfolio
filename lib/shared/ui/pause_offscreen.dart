import 'package:flutter/widgets.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// Stops every ticker below (marquees, floating cards) while the block is
/// off screen, and gives it its own layer. On the web a running animation
/// repaints the whole scene each frame, so an animation nobody sees still
/// costs frames while the page scrolls.
class PauseOffscreen extends StatefulWidget {
  const PauseOffscreen({super.key, required this.child});

  final Widget child;

  @override
  State<PauseOffscreen> createState() => _PauseOffscreenState();
}

class _PauseOffscreenState extends State<PauseOffscreen> {
  static int _seq = 0;
  final _key = Key('pause-offscreen-${_seq++}');
  bool _visible = true;

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: _key,
      onVisibilityChanged: (info) {
        final v = info.visibleFraction > 0;
        if (v != _visible && mounted) setState(() => _visible = v);
      },
      child: TickerMode(
        enabled: _visible,
        child: RepaintBoundary(child: widget.child),
      ),
    );
  }
}
