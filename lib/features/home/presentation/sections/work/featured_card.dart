import 'package:flutter/material.dart';

import '../../../../../core/theme/tokens.dart';
import '../../../../../shared/ui/app_icon.dart';
import '../../../../../shared/ui/buttons.dart';
import '../../../../../shared/ui/interactive.dart';
import '../../../../../shared/ui/tech_tag.dart';
import '../../../data/content.dart';
import 'stages.dart';
import 'viz.dart';

/// `.built` background: color-mix(bgAlt 45%, surface).
final Color _builtBg = Color.lerp(C.surface, C.bgAlt, .45)!;

/// Featured project card (HANDOFF §4.4): top part (stage + viz | text) and
/// the bottom row of three "what I built" columns.
class FeaturedCard extends StatelessWidget {
  const FeaturedCard(this.project, {super.key});

  final Json project;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final narrow = Bp.isLg(w);
    final visual = project.m('visual');
    final imageRight = visual.so('side') == 'right';

    return HoverRegion(
      builder: (context, hovered) {
        final vis = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProjectStage(visual, hovered: hovered),
            const SizedBox(height: 14),
            VizBox(project.m('viz')),
          ],
        );
        final txt = Padding(
          padding: EdgeInsets.only(top: narrow ? 0 : 12),
          child: _TextColumn(project, w: w),
        );

        final Widget top;
        if (narrow) {
          top = Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [vis, const SizedBox(height: 20), txt],
            ),
          );
        } else {
          final visCell = Expanded(flex: 110, child: vis);
          final txtCell = Expanded(flex: 100, child: txt);
          top = Padding(
            padding: imageRight
                ? const EdgeInsets.fromLTRB(40, 22, 22, 32)
                : const EdgeInsets.fromLTRB(22, 22, 40, 32),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: imageRight
                  ? [txtCell, const SizedBox(width: 48), visCell]
                  : [visCell, const SizedBox(width: 48), txtCell],
            ),
          );
        }

        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: C.surface,
            border: Border.all(color: C.line),
            borderRadius: BorderRadius.circular(Layout.radiusCard),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              top,
              _BuiltRow(project.lm('columns'), stacked: narrow),
            ],
          ),
        );
      },
    );
  }
}

class _TextColumn extends StatelessWidget {
  const _TextColumn(this.p, {required this.w});

  final Json p;
  final double w;

  @override
  Widget build(BuildContext context) {
    final work = site.m('work');
    final sm = Bp.isSm(w);
    // ≤ 980 the wireframe already uses the 26px featured title.
    final h3 = T.h3Featured(Bp.isLg(w) ? Bp.type : w);

    Widget who(String label, String value) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            smallLabel(label),
            const SizedBox(height: 2),
            Text(value, style: T.style(15, weight: 500, height: 1.55)),
          ],
        );
    final role = who(work.s('roleLabel'), p.s('role'));
    final time = who(work.s('timelineLabel'), p.s('timeline'));

    final link = p.mo('link');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Title: app icon 52 + H3 + subtitle.
        Row(
          children: [
            AppIcon(p.s('icon'), size: 52),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    headingLevel: 3,
                    child: Text(p.s('title'), style: h3),
                  ),
                  Text(p.s('subtitle'),
                      style: T.style(14, height: 1.55, color: C.ink3)),
                ],
              ),
            ),
          ],
        ),
        // Role / Timeline with top and bottom rules.
        Container(
          margin: const EdgeInsets.only(top: 20),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: const BoxDecoration(
            border: Border.symmetric(
                horizontal: BorderSide(color: C.line)),
          ),
          child: sm
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [role, const SizedBox(height: 10), time],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: role),
                    const SizedBox(width: 16),
                    Expanded(child: time),
                  ],
                ),
        ),
        const SizedBox(height: 18),
        Text(p.s('body'), style: T.body(w)),
        const SizedBox(height: 16),
        _Outcome(label: work.s('outcomeLabel'), text: p.s('outcome')),
        const SizedBox(height: 24),
        EqualGrid(
          columns: sm ? 2 : 3,
          gap: 16,
          children: [
            for (final f in p.lm('facts'))
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(f.s('value'), style: T.factNumber(w)),
                  const SizedBox(height: 4),
                  Text(f.s('label'),
                      style: T.style(13.5, height: 1.35, color: C.ink3)),
                ],
              ),
          ],
        ),
        const SizedBox(height: 24),
        // Layer chips + link (or fallback text).
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 16,
          runSpacing: 12,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [for (final l in p.ls('layers')) _LayerChip(l)],
            ),
            if (link != null)
              ArrowLink(label: link.s('label'), url: link.s('url'))
            else if (p.so('linkFallback') != null)
              Text(p.s('linkFallback'),
                  style: T.style(15, height: 1.55, color: C.ink3)),
          ],
        ),
      ],
    );
  }
}

class _LayerChip extends StatelessWidget {
  const _LayerChip(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 3),
        decoration: BoxDecoration(
          color: C.accentSoft,
          borderRadius: BorderRadius.circular(Layout.radiusPill),
        ),
        child: Text(label,
            style: T.style(13, weight: 500, height: 1.55, color: C.accentInk)),
      );
}

/// Outcome box: accentSoft, 3px accent bar on the left, right corners 10.
class _Outcome extends StatelessWidget {
  const _Outcome({required this.label, required this.text});
  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.horizontal(right: Radius.circular(10)),
      child: ColoredBox(
        color: C.accentSoft,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(17, 12, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  smallLabel(label, color: C.accentInk, weight: 500),
                  const SizedBox(height: 2),
                  Text(text, style: T.style(15.5, height: 1.5)),
                ],
              ),
            ),
            const Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 3,
              child: ColoredBox(color: C.accent),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom row: 3 columns (stacked ≤ 980) with rules between them.
class _BuiltRow extends StatelessWidget {
  const _BuiltRow(this.columns, {required this.stacked});
  final List<Json> columns;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    Widget col(Json c) => Padding(
          padding: const EdgeInsets.fromLTRB(26, 22, 26, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              smallLabel(c.s('label')),
              // Wireframe: the label's 12px bottom margin collapses with the
              // title's 4px top margin.
              const SizedBox(height: 12),
              Text(c.s('title'),
                  style: T.style(16,
                      weight: 500, height: 1.55, trackingEm: -0.02)),
              const SizedBox(height: 6),
              Text(c.s('body'),
                  style: T.style(15, height: 1.55, color: C.ink2)),
              const SizedBox(height: 12),
              TechTagWrap(c['tags'] as List),
            ],
          ),
        );

    const rule = BorderSide(color: C.line);
    final children = <Widget>[];
    for (var i = 0; i < columns.length; i++) {
      final cell = DecoratedBox(
        decoration: BoxDecoration(
          border: i == 0
              ? null
              : stacked
                  ? const Border(top: rule)
                  : const Border(left: rule),
        ),
        child: col(columns[i]),
      );
      children.add(stacked ? cell : Expanded(child: cell));
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: _builtBg,
        border: const Border(top: rule),
      ),
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            )
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
    );
  }
}
