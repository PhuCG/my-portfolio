import 'package:flutter/material.dart';

import '../../../../../core/motion.dart';
import '../../../../../core/theme/tokens.dart';
import '../../../../../shared/ui/interactive.dart';
import '../../../data/content.dart';

/// About photo grid (HANDOFF §4.8): 3 columns (1.25 : 1 : 1) × 2 rows, gap
/// 10, frame 1 : 0.86. `tall` spans both rows of column 1, the two `small`
/// photos fill the top row of columns 2–3 and `wide` spans them below.
class AboutPhotoGrid extends StatelessWidget {
  const AboutPhotoGrid({super.key, required this.photos});

  final List<Json> photos;

  static const _gap = 10.0;

  Json? _slot(String slot, [int index = 0]) {
    final list = photos.where((p) => p.so('slot') == slot).toList();
    return index < list.length ? list[index] : null;
  }

  @override
  Widget build(BuildContext context) {
    final tall = _slot('tall');
    final small1 = _slot('small');
    final small2 = _slot('small', 1);
    final wide = _slot('wide');

    Widget cell(Json? p) => p == null ? const SizedBox() : _Photo(photo: p);

    return AspectRatio(
      aspectRatio: 1 / 0.86,
      child: LayoutBuilder(
        builder: (context, c) {
          final unit = (c.maxWidth - _gap * 2) / 3.25;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: unit * 1.25, child: cell(tall)),
              const SizedBox(width: _gap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: cell(small1)),
                          const SizedBox(width: _gap),
                          Expanded(child: cell(small2)),
                        ],
                      ),
                    ),
                    const SizedBox(height: _gap),
                    Expanded(child: cell(wide)),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.photo});

  final Json photo;

  /// CSS `object-position: "x% y%"` → [Alignment].
  static Alignment _focus(String? v) {
    if (v == null) return Alignment.center;
    final parts = v.split(RegExp(r'\s+'));
    double pct(String s) =>
        (double.tryParse(s.replaceAll('%', '')) ?? 50) / 100;
    final x = pct(parts[0]);
    final y = parts.length > 1 ? pct(parts[1]) : 0.5;
    return Alignment(x * 2 - 1, y * 2 - 1);
  }

  @override
  Widget build(BuildContext context) {
    final still = reducedMotion(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(Layout.radiusCard),
      child: HoverRegion(
        builder: (context, hovered) => Stack(
          fit: StackFit.expand,
          children: [
            AnimatedScale(
              scale: hovered && !still ? 1.03 : 1,
              duration: still ? Duration.zero : Motion.lift,
              curve: Motion.ease,
              child: Image.asset(
                photo.s('src'),
                fit: BoxFit.cover,
                alignment: _focus(photo.so('focus')),
                filterQuality: FilterQuality.high,
                semanticLabel: photo.s('alt'),
              ),
            ),
            // Narrow cells (mobile) get a tighter inset; a caption wider
            // than its cell is clipped by the frame, as in the wireframe.
            LayoutBuilder(
              builder: (context, c) {
                final inset = c.maxWidth < 140 ? 6.0 : 10.0;
                return Stack(
                  children: [
                    Positioned(
                      left: inset,
                      bottom: inset,
                      child: ExcludeSemantics(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: inset < 10 ? 8 : 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: C.inverse.withValues(alpha: .72),
                            borderRadius:
                                BorderRadius.circular(Layout.radiusPill),
                          ),
                          child: Text(
                            photo.s('caption'),
                            maxLines: 1,
                            softWrap: false,
                            style: T.style(12.5, height: 1.4, color: C.surface),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
