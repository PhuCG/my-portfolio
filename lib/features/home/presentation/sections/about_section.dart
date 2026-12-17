import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/ui/eyebrow.dart';
import '../../../../shared/ui/reveal.dart';
import '../../../../shared/ui/section_shell.dart';
import '../../data/content.dart';
import 'package:portfolio/shared/ui/balanced_text.dart';
import 'about/photo_grid.dart';

/// About (HANDOFF §4.8): `bgAlt`, two columns centred vertically (gap 72).
/// Left: 4-photo grid. Right: eyebrow, H2, 2 paragraphs, 4 traits.
/// ≤ 980: one column, photos first (gap 40).
class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final d = site.m('about');
    final w = MediaQuery.sizeOf(context).width;
    final photos = Reveal(child: AboutPhotoGrid(photos: d.lm('photos')));
    final bio = Reveal(child: _Bio(data: d, width: w));

    return SectionShell(
      color: C.bgAlt,
      child: Bp.isLg(w)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [photos, const SizedBox(height: 40), bio],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: photos),
                const SizedBox(width: 72),
                Expanded(child: bio),
              ],
            ),
    );
  }
}

class _Bio extends StatelessWidget {
  const _Bio({required this.data, required this.width});

  final Json data;
  final double width;

  @override
  Widget build(BuildContext context) {
    final paragraphs = data.ls('paragraphs');
    final traits = data.lm('traits');
    final oneCol = Bp.isSm(width);

    final rows = <Widget>[];
    if (oneCol) {
      for (final t in traits) {
        rows.add(_Trait(trait: t));
      }
    } else {
      for (var i = 0; i < traits.length; i += 2) {
        rows.add(Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _Trait(trait: traits[i])),
            const SizedBox(width: 24),
            Expanded(
              child: i + 1 < traits.length
                  ? _Trait(trait: traits[i + 1])
                  : const SizedBox(),
            ),
          ],
        ));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Eyebrow(data.s('eyebrow')),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          headingLevel: 2,
          child: BalancedText(data.s('headline'), style: T.h2(width)),
        ),
        for (var i = 0; i < paragraphs.length; i++) ...[
          SizedBox(height: i == 0 ? 20 : 16),
          Text(paragraphs[i], style: T.body(width)),
        ],
        const SizedBox(height: 28),
        ...rows,
      ],
    );
  }
}

class _Trait extends StatelessWidget {
  const _Trait({required this.trait});

  final Json trait;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: C.line)),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 0, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trait.s('title'),
                  style: T.style(15.5, weight: 500, height: 1.55),
                ),
                Text(
                  trait.s('body'),
                  style: T.style(15.5, height: 1.55, color: C.ink3),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            top: 20,
            child: Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: C.accent,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
