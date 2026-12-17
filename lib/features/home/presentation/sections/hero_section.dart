import 'package:flutter/material.dart';

import '../../../../core/motion.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/ui/app_icon.dart';
import '../../../../shared/ui/buttons.dart';
import '../../../../shared/ui/eyebrow.dart';
import '../../../../shared/ui/marquee.dart';
import '../../../../shared/ui/section_shell.dart';
import '../../data/content.dart';
import '../page_nav.dart';
import 'hero/halo.dart';
import 'hero/hero_cluster.dart';
import 'hero/text_utils.dart';

/// Hero (HANDOFF §4.2): halo, text column + decorative device cluster, then
/// the "Built for" strip.
class HeroSection extends StatelessWidget {
  const HeroSection({super.key});

  static const _halo = [
    HaloSpec(rx: 900, ry: 440, fx: .92, fy: -.10, color: C.accentSoft),
  ];

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final one = Bp.isLg(w);

    final Widget grid;
    if (one) {
      grid = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _HeroText(),
          const SizedBox(height: 40),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: const HeroCluster(),
            ),
          ),
        ],
      );
    } else {
      grid = const Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(flex: 102, child: _HeroText()),
          SizedBox(width: 48),
          Expanded(flex: 100, child: HeroCluster()),
        ],
      );
    }

    return CustomPaint(
      painter: const HaloPainter(_halo),
      child: SectionShell(
        padTop: 72,
        padBottom: 0,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            grid,
            const SizedBox(height: 64),
            const _Clients(),
          ],
        ),
      ),
    );
  }
}

class _HeroText extends StatelessWidget {
  const _HeroText();

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final hero = site.m('hero');
    final lead = T.lead(w);
    final primary = hero.m('primaryCta');
    final secondary = hero.mo('secondaryCta');
    final secondaryUrl = resolveHref(secondary?.so('href'));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Eyebrow(hero.s('eyebrow')),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          headingLevel: 1,
          child: BalancedText(hero.s('headline'), style: T.h1(w)),
        ),
        const SizedBox(height: 24),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: chWidth(context, lead) * 56),
          child: Text(hero.s('lead'), style: lead),
        ),
        const SizedBox(height: 34),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            PillButton(
              label: primary.s('label'),
              onTap: () => PageNav.scrollTo(context, primary.s('target')),
            ),
            if (secondary != null && secondaryUrl != null)
              PillButton(
                label: secondary.s('label'),
                variant: PillVariant.outline,
                url: secondaryUrl,
              ),
          ],
        ),
        const SizedBox(height: 34),
        Wrap(
          spacing: 22,
          runSpacing: 22,
          children: [
            for (final q in hero.lm('quick'))
              Text.rich(
                TextSpan(children: [
                  TextSpan(
                    text: q.s('value'),
                    style: T.style(14.5, weight: 500, color: C.ink),
                  ),
                  TextSpan(
                    text: RegExp(r'^[:;,.]').hasMatch(q.s('label'))
                        ? q.s('label')
                        : ' ${q.s('label')}',
                  ),
                ]),
                style: T.style(14.5, height: 1.55, color: C.ink3),
              ),
          ],
        ),
      ],
    );
  }
}

/// "Built for" strip: fixed label + 42 s marquee with faded edges; a centred
/// Wrap with reduced motion.
class _Clients extends StatelessWidget {
  const _Clients();

  @override
  Widget build(BuildContext context) {
    final hero = site.m('hero');
    final items = [
      for (final c in hero.lm('clients'))
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(c.s('icon'), size: 30),
            const SizedBox(width: 9),
            Text(c.s('name'), style: T.style(16, weight: 500, color: C.ink2)),
          ],
        ),
    ];
    final still = reducedMotion(context);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: C.line)),
      ),
      child: Row(
        // The wrapped (reduced motion) list can be several rows tall: keep the
        // label level with the first row.
        crossAxisAlignment:
            still ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(top: still ? 4 : 0),
            child:
                Text(hero.s('clientsLabel'), style: T.style(14, color: C.ink3)),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: still
                ? Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 40,
                    runSpacing: 14,
                    children: items,
                  )
                : Marquee(
                    height: 30,
                    loop: const Duration(seconds: 42),
                    gap: 40,
                    children: items,
                  ),
          ),
        ],
      ),
    );
  }
}
