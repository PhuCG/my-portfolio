import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/ui/eyebrow.dart';
import '../../../../shared/ui/reveal.dart';
import '../../../../shared/ui/section_shell.dart';
import '../../data/content.dart';
import 'package:portfolio/shared/ui/balanced_text.dart';

/// Experience (HANDOFF §4.7): eyebrow, H2, ruled list. Each row: period 150
/// · organisation 260 (name + role) · body. ≤ 980: period | rest. ≤ 600:
/// stacked.
///
/// It follows Approach on the same background, so it has no top padding
/// (wireframe `.path{padding-top:0}`).
class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final d = site.m('experience');
    final w = MediaQuery.sizeOf(context).width;
    return SectionShell(
      padTop: 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow(d.s('eyebrow')),
          const SizedBox(height: 16),
          Semantics(
            header: true,
            headingLevel: 2,
            child: BalancedText(d.s('headline'), style: T.h2(w)),
          ),
          const SizedBox(height: 32),
          const Divider(height: 1, thickness: 1, color: C.line),
          for (final row in d.lm('rows'))
            Reveal(child: _ExperienceRow(row: row, width: w)),
        ],
      ),
    );
  }
}

class _ExperienceRow extends StatelessWidget {
  const _ExperienceRow({required this.row, required this.width});

  final Json row;
  final double width;

  @override
  Widget build(BuildContext context) {
    final period = Text(
      row.s('period'),
      style: T.style(15, height: 1.55, color: C.ink3),
    );
    final org = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          row.s('org'),
          style: T.style(T.step(width, 16, 17), weight: 500, height: 1.55),
        ),
        Text(
          row.s('role'),
          style: T.style(14.5, height: 1.55, color: C.accentInk),
        ),
      ],
    );
    final body = Text(
      row.s('body'),
      style: T.style(16, height: 1.55, color: C.ink2),
    );

    final Widget content;
    if (Bp.isSm(width)) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          period,
          const SizedBox(height: 2),
          org,
          const SizedBox(height: 2),
          body,
        ],
      );
    } else if (Bp.isLg(width)) {
      content = Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          SizedBox(width: 120, child: period),
          const SizedBox(width: 28),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [org, const SizedBox(height: 8), body],
            ),
          ),
        ],
      );
    } else {
      content = Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          SizedBox(width: 150, child: period),
          const SizedBox(width: 28),
          SizedBox(width: 260, child: org),
          const SizedBox(width: 28),
          Expanded(child: body),
        ],
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: C.line)),
      ),
      child: content,
    );
  }
}
