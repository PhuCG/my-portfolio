import 'package:flutter/material.dart';

/// One CSS `radial-gradient(RXpx RYpx at FX FY, color, transparent STOP)`
/// layer.
class HaloSpec {
  const HaloSpec({
    required this.rx,
    required this.ry,
    required this.fx,
    required this.fy,
    required this.color,
    this.stop = .7,
  });

  /// Ellipse radii in logical px.
  final double rx;
  final double ry;

  /// Centre as a fraction of the box (may be outside 0..1).
  final double fx;
  final double fy;

  final Color color;

  /// Where the colour has faded out (fraction of the radius).
  final double stop;
}

/// Paints an optional solid [background] then elliptical halos, clipped to
/// the box. Fades to the halo colour at alpha 0 (not black) so the edge
/// stays clean, like CSS premultiplied interpolation.
class HaloPainter extends CustomPainter {
  const HaloPainter(this.halos, {this.background});

  final List<HaloSpec> halos;
  final Color? background;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    canvas.save();
    canvas.clipRect(box);
    if (background != null) canvas.drawRect(box, Paint()..color = background!);
    for (final h in halos) {
      final c = Offset(size.width * h.fx, size.height * h.fy);
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.scale(1, h.ry / h.rx);
      final rect = Rect.fromCircle(center: Offset.zero, radius: h.rx);
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [h.color, h.color.withValues(alpha: 0)],
          stops: [0, h.stop],
        ).createShader(rect);
      canvas.drawRect(rect, paint);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(HaloPainter old) =>
      old.halos != halos || old.background != background;
}
