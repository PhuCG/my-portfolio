import 'package:flutter/material.dart';

import '../../../../core/motion.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/ui/interactive.dart';
import '../../../../shared/ui/marquee.dart';
import '../../../../shared/ui/svg_icon.dart';
import '../../data/content.dart';

/// Tech band (HANDOFF §4.5): `surface`, 1px rules top and bottom, two rows
/// running in opposite directions (60 s and 72 s a loop). Hovering the band
/// pauses both rows; the Pause / Play toggle at the right edge is required
/// (WCAG 2.2.2). Reduced motion: still, wrapped rows, no toggle.
class TechBand extends StatefulWidget {
  const TechBand({super.key});

  @override
  State<TechBand> createState() => _TechBandState();
}

class _TechBandState extends State<TechBand> {
  bool _paused = false;
  bool _hover = false;

  static const _rowHeight = 24.0;

  @override
  Widget build(BuildContext context) {
    final tech = site.m('tech');
    final rows = [
      for (final r in (tech['rows'] as List))
        [
          for (final it in (r as List))
            _TechItem((it as List)[0] as String, it[1] as String?),
        ],
    ];
    final still = reducedMotion(context);

    Widget body;
    if (still) {
      body = Padding(
        padding: const EdgeInsets.symmetric(horizontal: Layout.gutter),
        child: Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 40,
                runSpacing: 14,
                children: rows[i],
              ),
            ],
          ],
        ),
      );
    } else {
      final stopped = _paused || _hover;
      final toggle = _PauseToggle(
        paused: _paused,
        pauseLabel: tech.s('pauseLabel'),
        playLabel: tech.s('playLabel'),
        onTap: () => setState(() => _paused = !_paused),
      );
      final band = MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const SizedBox(height: 14),
              Marquee(
                height: _rowHeight,
                loop: Duration(seconds: i.isEven ? 60 : 72),
                reverse: i.isOdd,
                gap: 40,
                paused: stopped,
                pauseOnHover: false,
                fadeEdges: false,
                children: rows[i],
              ),
            ],
          ],
        ),
      );
      // On phones the toggle sits under the rows so it never covers a name.
      body = Bp.isSm(MediaQuery.sizeOf(context).width)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                band,
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.only(right: Layout.gutter),
                  child: toggle,
                ),
              ],
            )
          : Stack(
              children: [
                band,
                Positioned(
                  right: 16,
                  top: 0,
                  bottom: 0,
                  child: Center(child: toggle),
                ),
              ],
            );
    }

    return Semantics(
      container: true,
      label: tech.s('ariaLabel'),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: const BoxDecoration(
          color: C.surface,
          border: Border.symmetric(horizontal: BorderSide(color: C.line)),
        ),
        child: body,
      ),
    );
  }
}

/// Icon 20 (`ink2`) + name 15 `ink2`, gap 10.
class _TechItem extends StatelessWidget {
  const _TechItem(this.name, this.slug);
  final String name;
  final String? slug;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (slug != null) ...[
          SvgIcon(techIcon(slug!), size: 20, color: C.ink2),
          const SizedBox(width: 10),
        ],
        Text(name, style: T.style(15, height: 1.55, color: C.ink2)),
      ],
    );
  }
}

/// Pill toggle: height 32, padding 12, 1px `line`, `surface`, 13/500 `ink2`.
class _PauseToggle extends StatelessWidget {
  const _PauseToggle({
    required this.paused,
    required this.pauseLabel,
    required this.playLabel,
    required this.onTap,
  });

  final bool paused;
  final String pauseLabel;
  final String playLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = paused ? playLabel : pauseLabel;
    return Semantics(
      toggled: paused,
      child: Interactive(
        onTap: onTap,
        semanticLabel: label,
        builder: (context, hovered) => Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: C.surface,
            border: Border.all(color: C.line),
            borderRadius: BorderRadius.circular(Layout.radiusPill),
          ),
          child: ExcludeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgIcon(
                  uiIcon(paused ? 'play' : 'pause'),
                  size: 14,
                  color: C.ink2,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: T.style(13, weight: 500, height: 1, color: C.ink2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
