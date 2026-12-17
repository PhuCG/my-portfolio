import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/ui/eyebrow.dart';
import '../../../../shared/ui/reveal.dart';
import '../../../../shared/ui/section_shell.dart';
import '../../data/content.dart';
import 'work/featured_card.dart';
import 'work_more.dart';

/// Selected work (HANDOFF §4.4): bgAlt block, eyebrow + H2, the three
/// featured project cards, then the More work grid.
class WorkSection extends StatelessWidget {
  const WorkSection({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final work = site.m('work');
    final featured = work.lm('featured');

    // `.head{max-width:26ch}` at the body font size.
    final ch = (TextPainter(
      text: TextSpan(text: '0', style: T.body(w)),
      textDirection: TextDirection.ltr,
    )..layout())
        .width;

    return SectionShell(
      color: C.bgAlt,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: ch * 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(work.s('eyebrow')),
                  const SizedBox(height: 16),
                  Semantics(
                    header: true,
                    headingLevel: 2,
                    child: Text(work.s('headline'), style: T.h2(w)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 44),
          for (final p in featured) ...[
            Reveal(child: FeaturedCard(p)),
            const SizedBox(height: 28),
          ],
          // `.more{margin-top:72px}` after the last card's 28px margin.
          const SizedBox(height: 72),
          const WorkMoreGrid(),
        ],
      ),
    );
  }
}
