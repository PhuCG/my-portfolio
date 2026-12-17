import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/ui/buttons.dart';
import '../../../../shared/ui/interactive.dart';
import '../../../../shared/ui/links.dart';
import '../../data/content.dart';
import 'package:portfolio/shared/ui/balanced_text.dart';

/// Contact + footer (HANDOFF §4.9): `inverse` with an accent halo, big H2
/// (64 → 34, ~14 ch per line), lead, buttons, then the footer row inside
/// the same block (copyright left, links right, 1px `inverseLine` on top).
class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    final d = site.m('contact');
    final w = MediaQuery.sizeOf(context).width;

    final h2Style = T.style(
      T.fluid(w, 34, 64),
      weight: 500,
      height: 1.08,
      trackingEm: -0.03,
      color: C.inverseInk,
    );

    final buttons = <Widget>[
      if (resolveHref(d.m('primaryCta').s('href')) case final url?)
        PillButton(
          label: d.m('primaryCta').s('label'),
          variant: PillVariant.primary,
          focusColor: C.inverseInk,
          url: url,
        ),
      // "Download CV" stays hidden until the file exists (resolveHref → null).
      if (resolveHref(d.m('secondaryCta').s('href')) case final url?)
        PillButton(
          label: d.m('secondaryCta').s('label'),
          variant: PillVariant.outlineOnDark,
          url: url,
        ),
    ];

    return CustomPaint(
      painter: const _HaloPainter(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
            Layout.gutter, 112, Layout.gutter, 40),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
                maxWidth: Layout.maxWidth - Layout.gutter * 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  constraints:
                      BoxConstraints(maxWidth: _chWidth(h2Style, 14)),
                  child: Semantics(
                    header: true,
                    headingLevel: 2,
                    child: BalancedText(d.s('headline'), style: h2Style),
                  ),
                ),
                const SizedBox(height: 18),
                ConstrainedBox(
                  constraints: BoxConstraints(
                      maxWidth: _chWidth(T.lead(w), 56)),
                  child: Text(
                    d.s('lead'),
                    style: T.lead(w, color: C.inverseInk2),
                  ),
                ),
                if (buttons.isNotEmpty) ...[
                  const SizedBox(height: 34),
                  Wrap(spacing: 12, runSpacing: 12, children: buttons),
                ],
                const SizedBox(height: 96),
                _Footer(data: d.m('footer')),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Width of [n] CSS `ch` units (the "0" advance) in [style].
  static double _chWidth(TextStyle style, double n) {
    final tp = TextPainter(
      text: TextSpan(text: '0', style: style.copyWith(letterSpacing: 0)),
      textDirection: TextDirection.ltr,
    )..layout();
    final w = tp.width * n;
    tp.dispose();
    return w;
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.data});

  final Json data;

  @override
  Widget build(BuildContext context) {
    final links = [
      for (final l in data.lm('links'))
        if (resolveHref(l.s('href')) case final url?)
          (label: l.s('label'), url: url),
    ];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 24),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: C.inverseLine)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 12,
        children: [
          Text(
            data.s('copyright'),
            style: T.style(14, height: 1.55, color: C.inverseInk3),
          ),
          Wrap(
            spacing: 20,
            runSpacing: 8,
            children: [
              for (final l in links) _FooterLink(label: l.label, url: l.url),
            ],
          ),
        ],
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.url});

  final String label;
  final String url;

  @override
  Widget build(BuildContext context) {
    return ExternalLink(
      url: url,
      builder: (ctx, open) => Interactive(
        onTap: open,
        isButton: false,
        radius: 4,
        focusColor: C.inverseInk,
        builder: (ctx, hovered) => Text(
          label,
          style: T.style(14, height: 1.55, color: C.inverseInk2).copyWith(
            decoration:
                hovered ? TextDecoration.underline : TextDecoration.none,
            decorationColor: C.inverseInk2,
          ),
        ),
      ),
    );
  }
}

/// `radial-gradient(760px 380px at 88% 0%, accent 36%, transparent 70%)`
/// on `inverse` (HANDOFF §3).
class _HaloPainter extends CustomPainter {
  const _HaloPainter();

  static const _rx = 760.0;
  static const _ry = 380.0;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = C.inverse);
    canvas.save();
    canvas.clipRect(rect);
    canvas.translate(size.width * .88, 0);
    canvas.scale(1, _ry / _rx);
    const circle = Rect.fromLTRB(-_rx, -_rx, _rx, _rx);
    canvas.drawRect(
      circle,
      Paint()
        ..shader = RadialGradient(
          colors: [
            C.accent.withValues(alpha: .36),
            C.accent.withValues(alpha: 0),
          ],
          stops: const [0, .7],
        ).createShader(circle),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HaloPainter oldDelegate) => false;
}
