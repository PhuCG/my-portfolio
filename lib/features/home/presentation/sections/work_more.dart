import 'package:flutter/material.dart';

import '../../../../core/motion.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/ui/app_icon.dart';
import '../../../../shared/ui/buttons.dart';
import '../../../../shared/ui/interactive.dart';
import '../../../../shared/ui/reveal.dart';
import '../../../../shared/ui/svg_icon.dart';
import '../../../../shared/ui/tech_tag.dart';
import '../../data/content.dart';
import 'more/bento_layout.dart';

/// "More work" (HANDOFF §4.4): title + note, then a bento grid of tiles
/// (3 columns, 2 at ≤ 980, 1 at ≤ 600; `span: 2` tiles take two columns).
/// Placed by WorkSection inside its content column, on `bgAlt`.
class WorkMoreGrid extends StatelessWidget {
  const WorkMoreGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final work = site.m('work');
    final tiles = work.lm('more');
    final w = MediaQuery.sizeOf(context).width;
    final cols = Bp.isSm(w) ? 1 : (Bp.isLg(w) ? 2 : 3);

    final title = Semantics(
      header: true,
      headingLevel: 3,
      child: Text(
        work.s('moreTitle'),
        style: T.style(28, weight: 500, height: 1.25, trackingEm: -0.02),
      ),
    );
    final note = Text(
      work.s('moreNote'),
      style: T.style(15, height: 1.55, color: C.ink3),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (Bp.isSm(w))
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [title, note],
          )
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: title),
              const SizedBox(width: 24),
              Flexible(child: note),
            ],
          ),
        const SizedBox(height: 20),
        BentoGrid(
          columns: cols,
          gap: 18,
          spans: [for (final t in tiles) (t.n('span') ?? 1).toInt()],
          children: [for (final t in tiles) Reveal(child: _Tile(t))],
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.data);
  final Json data;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final still = reducedMotion(context);
    final big = (data['big'] as List?) ?? const [];
    final items = data.lm('items');
    final link = data.mo('link');
    final tags = (data['tags'] as List?) ?? const [];
    final body = data.so('body');
    final result = data.so('result');

    final top = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: _gapped([
        _Head(data),
        if (body != null)
          Text(body, style: T.style(15.5, height: 1.55, color: C.ink2)),
        if (items.isNotEmpty) _SideItems(items),
        if (big.isNotEmpty) _BigRow(big, compact: Bp.isSm(w)),
        if (result != null) _Result(result),
      ]),
    );

    final hasBottom = tags.isNotEmpty || link != null;
    final content = hasBottom
        ? PinBottom(
            top: top,
            gap: 12,
            bottom: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: _TagRow(
                tags: tags,
                link: link,
                inline: Bp.isSm(w),
              ),
            ),
          )
        : top;

    return HoverRegion(
      builder: (context, hovered) => Lift(
        lifted: hovered,
        dy: 4,
        duration: Motion.card,
        child: AnimatedContainer(
          duration: still ? Duration.zero : Motion.card,
          curve: Motion.ease,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: C.surface,
            border: Border.all(color: C.line),
            borderRadius: BorderRadius.circular(Layout.radiusCard),
            boxShadow: hovered && !still ? Shadows.cardHover : const [],
          ),
          child: content,
        ),
      ),
    );
  }
}

List<Widget> _gapped(List<Widget> children, [double gap = 12]) => [
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0) SizedBox(height: gap),
        children[i],
      ],
    ];

/// Icon(s) or monogram, name 19/500 and meta 13.5 `ink3`.
class _Head extends StatelessWidget {
  const _Head(this.data);
  final Json data;

  @override
  Widget build(BuildContext context) {
    final icons = data.ls('icons');
    final mono = data.so('monogram');
    return Row(
      children: [
        if (icons.isNotEmpty)
          _IconStack(icons)
        else if (mono != null)
          Monogram(mono, size: 42),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                headingLevel: 4,
                child: Text(
                  data.s('title'),
                  style: T.style(19,
                      weight: 500, height: 1.55, trackingEm: -0.02),
                ),
              ),
              Text(
                data.s('meta'),
                style: T.style(13.5, height: 1.55, color: C.ink3),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// App icons 42, each next one overlapping the previous by 10px with a 2px
/// `surface` ring around it (drawn outside the icon, like the wireframe's
/// `box-shadow: 0 0 0 2px`).
class _IconStack extends StatelessWidget {
  const _IconStack(this.icons);
  final List<String> icons;

  static const _size = 42.0;
  static const _step = _size - 10;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _size + _step * (icons.length - 1),
      height: _size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < icons.length; i++) ...[
            if (i > 0)
              Positioned(
                left: _step * i - 2,
                top: -2,
                child: Container(
                  width: _size + 4,
                  height: _size + 4,
                  decoration: BoxDecoration(
                    color: C.surface,
                    borderRadius: BorderRadius.circular(_size * .22 + 2),
                  ),
                ),
              ),
            Positioned(
              left: _step * i,
              top: 0,
              child: AppIcon(icons[i], size: _size),
            ),
          ],
        ],
      ),
    );
  }
}

/// Big numbers (40/500, 32 at ≤ 600) with a small 13 `ink3` label below,
/// wrapping with gaps 14 (rows) × 28 (columns).
class _BigRow extends StatelessWidget {
  const _BigRow(this.items, {required this.compact});
  final List items;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 28,
      runSpacing: 14,
      children: [
        for (final raw in items)
          MergeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (raw as List)[0] as String,
                  style: T.style(compact ? 32 : 40,
                      weight: 500, height: 1, trackingEm: -0.03),
                ),
                const SizedBox(height: 4),
                Text(
                  raw[1] as String,
                  style: T.style(13, height: 1.55, color: C.ink3),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Result line: 14.5 `ink`, 2px accent bar on the left, 12px inset.
class _Result extends StatelessWidget {
  const _Result(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 12),
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: C.accent, width: 2)),
      ),
      child: Text(text, style: T.style(14.5, height: 1.55)),
    );
  }
}

/// Side projects: 3 columns (1 at ≤ 600), gap 16; icon 30 + name + one line.
class _SideItems extends StatelessWidget {
  const _SideItems(this.items);
  final List<Json> items;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final cells = [for (final it in items) _SideItem(it)];
    if (Bp.isSm(w)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: _gapped(cells, 16),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < cells.length; i++) ...[
          if (i > 0) const SizedBox(width: 16),
          Expanded(child: cells[i]),
        ],
      ],
    );
  }
}

class _SideItem extends StatelessWidget {
  const _SideItem(this.data);
  final Json data;

  @override
  Widget build(BuildContext context) {
    final icon = data.so('icon');
    final mono = data.so('monogram');
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null)
          AppIcon(icon, size: 30)
        else if (mono != null)
          Monogram(mono, size: 30),
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(children: [
              TextSpan(
                text: '${data.s('name')}\n',
                style: T.style(14.5, weight: 500, height: 1.55),
              ),
              TextSpan(text: data.s('body')),
            ]),
            style: T.style(14.5, height: 1.55, color: C.ink2),
          ),
        ),
      ],
    );
  }
}

/// Tech tags; the link (if any) sits at the end of the last line,
/// right-aligned (CSS `margin-left: auto` inside a wrapping flex row). With
/// [inline] (≤ 600) the link simply follows the tags.
class _TagRow extends StatelessWidget {
  const _TagRow({required this.tags, required this.link, required this.inline});
  final List tags;
  final Json? link;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final url = link == null ? null : resolveHref(link!.so('url'));
    final label = link?.so('label');
    final tagWidgets = [for (final t in tags) TechTag.fromContent(t as Object)];
    if (url == null || label == null) {
      return Wrap(spacing: 6, runSpacing: 6, children: tagWidgets);
    }
    final real = ArrowLink(label: label, url: url);
    if (inline) {
      return Wrap(
        spacing: 6,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [...tagWidgets, real],
      );
    }
    // A same-size invisible placeholder reserves room on the last line; the
    // real link is pinned to the bottom-right corner over it.
    return Stack(
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ...tagWidgets,
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: ExcludeSemantics(
                child: Opacity(opacity: 0, child: _LinkGhost(label)),
              ),
            ),
          ],
        ),
        Positioned(right: 0, bottom: 0, child: real),
      ],
    );
  }
}

/// Same box as [ArrowLink] (vertical padding 4, 14.5/500 label, 4 gap,
/// 15px icon) without the link itself.
class _LinkGhost extends StatelessWidget {
  const _LinkGhost(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: T.meta(size: 14.5, weight: 500, color: C.accentInk)),
          const SizedBox(width: 4),
          SvgIcon(uiIcon('arrow-up-right'), size: 15, color: C.accentInk),
        ],
      ),
    );
  }
}
