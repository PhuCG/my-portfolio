import 'package:flutter/material.dart';

import '../../../../../core/theme/tokens.dart';
import '../../../../../shared/ui/app_icon.dart';
import '../../../../../shared/ui/device_frames.dart';
import '../../../../../shared/ui/float_y.dart';
import '../../../data/content.dart';

/// Decorative device cluster on the right of the hero (`hero.cluster`):
/// tilted browser, two phones, two floating chips. Box ratio 1 : 0.92.
/// Every element floats 10px (5–8 s, offset phases); still with reduced
/// motion (FloatY handles it). Hidden from screen readers.
class HeroCluster extends StatelessWidget {
  const HeroCluster({super.key});

  static (double, double) _tilt(String? css) {
    double pick(String axis) {
      final m = RegExp('rotate$axis\\((-?[\\d.]+)deg\\)').firstMatch(css ?? '');
      return m == null ? 0 : double.parse(m.group(1)!);
    }

    return (pick('Y'), pick('X'));
  }

  @override
  Widget build(BuildContext context) {
    final cluster = site.m('hero').m('cluster');
    final browser = cluster.m('browser');
    final phones = cluster.lm('phones');
    final chips = cluster.lm('chips');
    final tilt = cluster.m('tilt');
    final (ry, rx) = _tilt(tilt.so('browser'));
    final phoneTilt =
        (tilt['phones'] as List).map((e) => (e as num).toDouble()).toList();
    final narrow = Bp.isSm(MediaQuery.sizeOf(context).width);

    return ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: 1 / 0.92,
        child: LayoutBuilder(builder: (context, c) {
          final w = c.maxWidth;
          final h = c.maxHeight;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              // Browser: left 0, top 9%, width 86%.
              Positioned(
                left: 0,
                top: h * .09,
                width: w * .86,
                child: FloatY(
                  period: const Duration(seconds: 7),
                  child: Tilt3D(
                    rotateYDeg: ry,
                    rotateXDeg: rx,
                    perspective: 2200,
                    child: BrowserFrame(
                      image: browser.s('src'),
                      label: browser.s('label'),
                    ),
                  ),
                ),
              ),
              // Chips sit under the phones (DOM order in the wireframe).
              if (chips.isNotEmpty)
                Positioned(
                  left: narrow ? 0 : -w * .03,
                  bottom: h * .14,
                  child: FloatY(
                    period: const Duration(seconds: 5),
                    child: _Chip(chips[0]),
                  ),
                ),
              if (chips.length > 1)
                Positioned(
                  right: w * .04,
                  bottom: h * .01,
                  child: FloatY(
                    period: const Duration(seconds: 5),
                    phase: .5,
                    child: _Chip(chips[1]),
                  ),
                ),
              // Phone 2: flush right, top 9%, width 27%.
              if (phones.length > 1)
                Positioned(
                  right: 0,
                  top: h * .09,
                  width: w * .27,
                  child: FloatY(
                    period: const Duration(seconds: 8),
                    phase: .5,
                    child: Rotated(
                      deg: phoneTilt.length > 1 ? phoneTilt[1] : 5,
                      child: PhoneFrame.fromContent(phones[1]),
                    ),
                  ),
                ),
              // Phone 1: left 47%, top 23%, width 26%, on top.
              if (phones.isNotEmpty)
                Positioned(
                  left: w * .47,
                  top: h * .23,
                  width: w * .26,
                  child: FloatY(
                    period: const Duration(seconds: 6),
                    phase: 1 / 3,
                    child: Rotated(
                      deg: phoneTilt.isNotEmpty ? phoneTilt[0] : -6,
                      child: PhoneFrame.fromContent(phones[0]),
                    ),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.data);
  final Json data;

  @override
  Widget build(BuildContext context) {
    final icon = data.so('icon');
    final badge = data.so('badge');
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 9, 14, 9),
      decoration: BoxDecoration(
        color: C.surface,
        border: Border.all(color: C.line),
        borderRadius: BorderRadius.circular(14),
        boxShadow: Shadows.chip,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null)
            AppIcon(icon, size: 34)
          else if (badge != null)
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: C.accentSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(badge,
                  style: T.style(13.5, weight: 500, color: C.accentInk)),
            ),
          const SizedBox(width: 9),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(data.s('value'),
                  style: T.style(17,
                      weight: 500, height: 1.25, trackingEm: -.01)),
              Text(data.s('label'), style: T.style(13.5, height: 1.25)),
            ],
          ),
        ],
      ),
    );
  }
}
