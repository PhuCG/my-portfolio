import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../core/theme/tokens.dart';
import '../../../../../shared/ui/device_frames.dart';
import '../../../../../shared/ui/interactive.dart';
import '../../../data/content.dart';

/// Device stage of a featured project (HANDOFF §4.4): aspect 16 : 12.2,
/// radius 10, `visual.stageColor` background, optional accent glow, then the
/// devices of `visual.layout`. Devices lift while [hovered].
class ProjectStage extends StatelessWidget {
  const ProjectStage(this.visual, {super.key, required this.hovered});

  final Json visual;
  final bool hovered;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 12.2,
      child: LayoutBuilder(builder: (context, c) {
        final size = Size(c.maxWidth, c.maxHeight);
        final devices = switch (visual.s('layout')) {
          'pos-stage' => _posStage(size),
          _ => _browserPhone(size),
        };
        return ClipRRect(
          borderRadius: BorderRadius.circular(Layout.radiusStage),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: stageBackground(visual.s('stageColor'), size),
                ),
              ),
              if (visual.b('glow'))
                const Positioned.fill(
                    child: CustomPaint(painter: _GlowPainter())),
              // inset 0 0 0 1px rgba(15,23,42,.06), under the devices.
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Layout.radiusStage),
                    border: Border.all(color: const Color(0x0F0F172A)),
                  ),
                ),
              ),
              ...devices,
            ],
          ),
        );
      }),
    );
  }

  /// `browser+phone`: tilted browser (left 6%, top 11%, 80% wide), phone
  /// 25% wide at right 5%, 8% below the bottom edge, rotated flat.
  List<Widget> _browserPhone(Size s) {
    final web = visual.m('web');
    final tilt = visual.mo('tilt');
    return [
      Positioned(
        left: s.width * .06,
        top: s.height * .11,
        width: s.width * .80,
        child: Lift(
          lifted: hovered,
          dy: 4,
          child: Tilt3D.fromCss(
            tilt?.so('browser'),
            child: BrowserFrame(
              image: web.s('src'),
              label: visual.s('browserLabel'),
              semanticLabel: web.so('alt'),
            ),
          ),
        ),
      ),
      Positioned(
        right: s.width * .05,
        bottom: -s.height * .08,
        width: s.width * .25,
        child: Lift(
          lifted: hovered,
          dy: 10,
          child: Rotated(
            deg: (tilt?.n('phone') ?? 0).toDouble(),
            child: PhoneFrame.fromContent(visual.m('phone'), withLabel: true),
          ),
        ),
      ),
    ];
  }

  /// `pos-stage` (Play In The Box): iPad 73% wide, printed slip 21% wide
  /// rotated over it, silver phone 17% wide bottom-left.
  List<Widget> _posStage(Size s) {
    final tablet = visual.m('tablet');
    final slip = visual.m('slip');
    final phone = visual.m('phone');
    return [
      Positioned(
        left: s.width * .06,
        top: s.height * .09,
        width: s.width * .73,
        child: Lift(
          lifted: hovered,
          dy: 4,
          child: Tilt3D.fromCss(
            tablet.so('tilt'),
            child: TabletFrame(
              image: tablet.s('src'),
              semanticLabel: tablet.so('alt'),
            ),
          ),
        ),
      ),
      Positioned(
        right: s.width * .04,
        top: s.height * .22,
        width: s.width * .21,
        child: Lift(
          lifted: hovered,
          dy: 8,
          child: Rotated(
            deg: (slip.n('rotate') ?? 0).toDouble(),
            child: PrintedSlip(image: slip.s('src'), alt: slip.so('alt')),
          ),
        ),
      ),
      Positioned(
        left: s.width * .02,
        bottom: -s.height * .14,
        width: s.width * .17,
        child: Lift(
          lifted: hovered,
          dy: 10,
          child: Rotated(
            deg: (phone.n('rotate') ?? 0).toDouble(),
            child: PhoneFrame.fromContent(phone, withLabel: true),
          ),
        ),
      ),
    ];
  }
}

/// Stage background from content: "#RRGGBB" or a CSS
/// `linear-gradient(<angle>deg, #hex <stop>%, …)`.
BoxDecoration stageBackground(String css, Size size) {
  final g = cssLinearGradient(css, size);
  if (g != null) return BoxDecoration(gradient: g);
  return BoxDecoration(color: C.hex(css.trim()));
}

/// Parses a CSS `linear-gradient(<angle>deg, #hex <p>%, …)` for a box of
/// [size]. The gradient line follows CSS: it runs through the centre in the
/// angle's direction (0deg = up, clockwise) with length
/// |W·sinθ| + |H·cosθ|, so corners get the first / last stop.
LinearGradient? cssLinearGradient(String css, Size size) {
  final m = RegExp(r'linear-gradient\(\s*(-?[\d.]+)deg\s*,(.*)\)')
      .firstMatch(css.trim());
  if (m == null) return null;
  final angle = double.parse(m.group(1)!) * math.pi / 180;
  final colors = <Color>[];
  final stops = <double>[];
  for (final s
      in RegExp(r'(#[0-9a-fA-F]{6})\s*([\d.]+)?%?').allMatches(m.group(2)!)) {
    colors.add(C.hex(s.group(1)!));
    final p = s.group(2);
    stops.add(p == null ? double.nan : double.parse(p) / 100);
  }
  if (colors.length < 2) return null;
  // Missing stops: spread evenly (first 0, last 1).
  for (var i = 0; i < stops.length; i++) {
    if (stops[i].isNaN) stops[i] = i / (stops.length - 1);
  }
  final w = size.width, h = size.height;
  if (w == 0 || h == 0) return LinearGradient(colors: colors, stops: stops);
  final sx = math.sin(angle), cy = -math.cos(angle);
  final half = (w * sx.abs() + h * cy.abs()) / 2;
  final end = Alignment(sx * half / (w / 2), cy * half / (h / 2));
  return LinearGradient(
    begin: Alignment(-end.x, -end.y),
    end: end,
    colors: colors,
    stops: stops,
  );
}

/// `.stage.glow`: radial(460×280 at 50% 105%, accent 60% → 0 at 70%) over
/// radial(300×200 at 100% 0%, accent 28% → 0 at 70%).
class _GlowPainter extends CustomPainter {
  const _GlowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    _ellipse(canvas, Offset(size.width, 0), 300, 200, .28);
    _ellipse(canvas, Offset(size.width * .5, size.height * 1.05), 460, 280, .6);
  }

  void _ellipse(Canvas c, Offset center, double rx, double ry, double alpha) {
    c.save();
    c.translate(center.dx, center.dy);
    c.scale(1, ry / rx);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          C.accent.withValues(alpha: alpha),
          C.accent.withValues(alpha: 0),
        ],
        stops: const [0, .7],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: rx));
    c.drawCircle(Offset.zero, rx, paint);
    c.restore();
  }

  @override
  bool shouldRepaint(_GlowPainter old) => false;
}

/// Printed pickup slip: white paper, torn (zig-zag) bottom edge of 12 × 6 px
/// teeth, drop shadow towards the lower left.
class PrintedSlip extends StatelessWidget {
  const PrintedSlip({super.key, required this.image, this.alt});

  final String image;
  final String? alt;

  @override
  Widget build(BuildContext context) {
    final slip = CustomPaint(
      painter: const _SlipShadowPainter(),
      child: ClipPath(
        clipper: const _ZigZagClipper(),
        child: ColoredBox(
          color: C.surface,
          child: Image.asset(
            image,
            width: double.infinity,
            fit: BoxFit.fitWidth,
            filterQuality: FilterQuality.high,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
    if (alt == null) return ExcludeSemantics(child: slip);
    return Semantics(
        image: true, label: alt, child: ExcludeSemantics(child: slip));
  }
}

Path _zigZag(Size s) {
  const tooth = 12.0, depth = 6.0;
  final p = Path()
    ..moveTo(0, 0)
    ..lineTo(s.width, 0)
    ..lineTo(s.width, s.height - depth);
  // Teeth run from the left edge, like CSS background tiles.
  final n = (s.width / tooth).ceil();
  final pts = <Offset>[];
  for (var i = 0; i < n; i++) {
    final x0 = i * tooth;
    pts.add(Offset(x0, s.height - depth));
    pts.add(Offset(math.min(x0 + tooth / 2, s.width),
        x0 + tooth / 2 <= s.width ? s.height : s.height - depth));
  }
  for (final q in pts.reversed) {
    p.lineTo(q.dx, q.dy);
  }
  return p..close();
}

class _ZigZagClipper extends CustomClipper<Path> {
  const _ZigZagClipper();
  @override
  Path getClip(Size size) => _zigZag(size);
  @override
  bool shouldReclip(_ZigZagClipper old) => false;
}

/// drop-shadow(0 2px 2px rgba(11,18,32,.25))
/// drop-shadow(-14px 22px 24px rgba(11,18,32,.45))
class _SlipShadowPainter extends CustomPainter {
  const _SlipShadowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final path = _zigZag(size);
    for (final (dx, dy, blur, color) in const [
      (-14.0, 22.0, 24.0, Color(0x730B1220)),
      (0.0, 2.0, 2.0, Color(0x400B1220)),
    ]) {
      canvas.drawPath(
        path.shift(Offset(dx, dy)),
        Paint()
          ..color = color
          ..maskFilter = MaskFilter.blur(
              BlurStyle.normal, Shadow.convertRadiusToSigma(blur)),
      );
    }
  }

  @override
  bool shouldRepaint(_SlipShadowPainter old) => false;
}
