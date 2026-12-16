import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/ui/eyebrow.dart';
import '../../../../shared/ui/reveal.dart';
import '../../../../shared/ui/section_shell.dart';
import '../../data/content.dart';

/// Approach (HANDOFF §4.6): eyebrow, H2 and 4 layer rows on the left; the
/// inverse "loop" card with its accent halo on the right. One column at
/// ≤ 980.
class ApproachSection extends StatelessWidget {
  const ApproachSection({super.key});

  @override
  Widget build(BuildContext context) {
    final a = site.m('approach');
    final w = MediaQuery.sizeOf(context).width;
    final left = Reveal(child: _Layers(a));
    final right = Reveal(child: _LoopCard(a.m('loop')));

    // SectionShell constrains the column to 1160 *inside* its 24 gutters;
    // the wireframe's `.wrap` is 1160 including them (content 1112).
    return SectionShell(
      color: C.bg,
      maxWidth: Layout.maxWidth - Layout.gutter * 2,
      child: Bp.isLg(w)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [left, const SizedBox(height: 40), right],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: left),
                const SizedBox(width: 72),
                Expanded(child: right),
              ],
            ),
    );
  }
}

class _Layers extends StatelessWidget {
  const _Layers(this.a);
  final Json a;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final stacked = Bp.isSm(w);
    final nameStyle = T.style(Bp.isSm(w) ? 16 : 17, weight: 500, height: 1.55);
    final bodyStyle = T.style(16, height: 1.55, color: C.ink2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Eyebrow(a.s('eyebrow')),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          headingLevel: 2,
          child: Text(a.s('headline'), style: T.h2(w)),
        ),
        const SizedBox(height: 32),
        for (final l in a.lm('layers'))
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: C.line)),
            ),
            child: stacked
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.s('name'), style: nameStyle),
                      const SizedBox(height: 4),
                      Text(l.s('body'), style: bodyStyle),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                          width: 104, child: Text(l.s('name'), style: nameStyle)),
                      const SizedBox(width: 16),
                      Expanded(child: Text(l.s('body'), style: bodyStyle)),
                    ],
                  ),
          ),
      ],
    );
  }
}

class _LoopCard extends StatelessWidget {
  const _LoopCard(this.loop);
  final Json loop;

  @override
  Widget build(BuildContext context) {
    final steps = loop.lm('steps');
    return ClipRRect(
      borderRadius: BorderRadius.circular(Layout.radiusCard),
      child: CustomPaint(
        painter: const _HaloPainter(),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                headingLevel: 3,
                child: Text(
                  loop.s('title'),
                  style: T.style(22,
                      weight: 500,
                      height: 1.25,
                      trackingEm: -0.02,
                      color: C.inverseInk),
                ),
              ),
              const SizedBox(height: 6),
              Text(loop.s('lead'),
                  style: T.style(16, height: 1.55, color: C.inverseInk2)),
              const SizedBox(height: 20),
              for (var i = 0; i < steps.length; i++)
                _Step(index: i + 1, data: steps[i]),
            ],
          ),
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.index, required this.data});
  final int index;
  final Json data;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: C.inverseLine)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 30,
              child: Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: C.accentOnDark.withValues(alpha: .18),
                      shape: BoxShape.circle,
                    ),
                    child: Text('$index',
                        style: T.style(13,
                            weight: 500, height: 1, color: C.accentOnDark)),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data.s('title'),
                      style: T.style(16,
                          weight: 500, height: 1.55, color: C.inverseInk)),
                  Text(data.s('body'),
                      style: T.style(16, height: 1.55, color: C.inverseInk2)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// `inverse` fill + `radial-gradient(520px 260px at 100% 0%, accent 34%,
/// transparent 70%)` (HANDOFF §3).
class _HaloPainter extends CustomPainter {
  const _HaloPainter();

  static const _rx = 520.0;
  static const _ry = 260.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = C.inverse);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(size.width, 0);
    canvas.scale(1, _ry / _rx);
    final rect = Rect.fromCircle(center: Offset.zero, radius: _rx);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            C.accent.withValues(alpha: .34),
            C.accent.withValues(alpha: 0),
          ],
          stops: const [0, .7],
        ).createShader(rect),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HaloPainter oldDelegate) => false;
}
