import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// Device frames shared by the hero cluster and the project stages
/// (HANDOFF §4.4). Every frame sizes itself from the width its parent gives
/// it (W), like CSS container units in the wireframe.

enum PhoneFinish { graphite, silver }

PhoneFinish phoneFinish(String? v) =>
    v == 'silver' ? PhoneFinish.silver : PhoneFinish.graphite;

const _graphite = LinearGradient(
  begin: Alignment(-0.82, -0.57), // ≈145deg
  end: Alignment(0.82, 0.57),
  colors: [Color(0xFF6A6A74), Color(0xFF1A1A1F), Color(0xFF121216), Color(0xFF4A4A54)],
  stops: [0, .30, .70, 1],
);

const _silver = LinearGradient(
  begin: Alignment(-0.82, -0.57),
  end: Alignment(0.82, 0.57),
  colors: [Color(0xFFFBFBFD), Color(0xFFD4D4DB), Color(0xFFA7A7B2), Color(0xFFE9E9EF)],
  stops: [0, .28, .62, 1],
);

const _bezel = Color(0xFF050506);

/// Phone: metal body (radius 15%W, 1.3%W thick, light inner rim 0.35%W, dark
/// outer rim 0.4%W), black screen bezel 2.1%W (radius 13.6%W), status bar
/// 12.5%W (9:41, battery, dynamic island 29%W), then the capture cropped from
/// the top. Aspect 9 : 19.3. Decorative unless [semanticLabel] is given.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({
    super.key,
    required this.image,
    this.finish = PhoneFinish.graphite,
    this.statusBg = Colors.white,
    this.statusFg = const Color(0xFF111111),
    this.semanticLabel,
    this.shadow = true,
  });

  /// Builds from a content map: {src, alt?, frame?, statusBar:{bg,fg}}.
  factory PhoneFrame.fromContent(Map<String, dynamic> m,
      {bool withLabel = false}) {
    final sb = (m['statusBar'] as Map?)?.cast<String, dynamic>();
    return PhoneFrame(
      image: m['src'] as String,
      finish: phoneFinish(m['frame'] as String?),
      statusBg: sb == null ? Colors.white : C.hex(sb['bg'] as String),
      statusFg:
          sb == null ? const Color(0xFF111111) : C.hex(sb['fg'] as String),
      semanticLabel: withLabel ? m['alt'] as String? : null,
    );
  }

  final String image;
  final PhoneFinish finish;
  final Color statusBg;
  final Color statusFg;
  final String? semanticLabel;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final silver = finish == PhoneFinish.silver;
    final frame = AspectRatio(
      aspectRatio: 9 / 19.3,
      child: LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        final rBody = w * .15;
        return Container(
          decoration: BoxDecoration(
            gradient: silver ? _silver : _graphite,
            borderRadius: BorderRadius.circular(rBody),
            boxShadow: [
              BoxShadow(
                color: silver ? const Color(0x470B1220) : const Color(0x590B1220),
                spreadRadius: w * .004,
              ),
              if (shadow) ...Shadows.phone,
            ],
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(rBody),
            border: Border.all(
              color: silver ? const Color(0xB3FFFFFF) : const Color(0x2EFFFFFF),
              width: w * .0035,
            ),
          ),
          padding: EdgeInsets.all(w * .013),
          child: Container(
            decoration: BoxDecoration(
              color: _bezel,
              borderRadius: BorderRadius.circular(w * .136),
            ),
            padding: EdgeInsets.all(w * .021),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(w * (.136 - .021)),
              child: ColoredBox(
                color: statusBg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _StatusBar(w: w, fg: statusFg),
                    Expanded(
                      child: Image.asset(
                        image,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                        filterQuality: FilterQuality.high,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: frame);
    return Semantics(image: true, label: semanticLabel, child: ExcludeSemantics(child: frame));
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.w, required this.fg});
  final double w;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: w * .125,
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.fromLTRB(w * .08, w * .01, w * .08, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '9:41',
                    style: TextStyle(
                      fontFamily: T.family,
                      fontSize: w * .044,
                      fontWeight: FontWeight.w500,
                      fontVariations: const [FontVariation.weight(500)],
                      color: fg,
                      height: 1,
                    ),
                  ),
                  Opacity(
                    opacity: .75,
                    child: Container(
                      width: w * .085,
                      height: w * .04,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(w * .012),
                        border: Border.all(color: fg, width: w * .005),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: w * .026 - w * .021,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: w * .29,
                height: w * .076,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Browser window: white, radius 10, 1px rgba(15,23,42,.14) border, layered
/// shadow; 26px top bar (3 dots + pill [label]); capture 16 : 9.6 cropped
/// from the top-left.
class BrowserFrame extends StatelessWidget {
  const BrowserFrame({
    super.key,
    required this.image,
    required this.label,
    this.semanticLabel,
  });

  final String image;
  final String label;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final frame = Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0x240F172A)),
        boxShadow: Shadows.browser,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 26,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: const BoxDecoration(
                color: Color(0xFFF3F2F2),
                border: Border(bottom: BorderSide(color: Color(0xFFE4E2DE))),
              ),
              child: Row(
                children: [
                  for (var i = 0; i < 3; i++) ...[
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Color(0xFFCFCECE),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                  ],
                  const SizedBox(width: 5),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: const Color(0xFFE4E2DE)),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: T.style(10.5, color: C.ink3, height: 1.3),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            AspectRatio(
              aspectRatio: 16 / 9.6,
              child: Image.asset(
                image,
                fit: BoxFit.cover,
                alignment: Alignment.topLeft,
                filterQuality: FilterQuality.high,
                excludeFromSemantics: true,
              ),
            ),
          ],
        ),
      ),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: frame);
    return Semantics(image: true, label: semanticLabel, child: ExcludeSemantics(child: frame));
  }
}

/// iPad, silver: aspect 1.4, body radius 4.2%W, 0.8%W thick, black screen
/// border 2.6%W (radius 3.4%W), capture cropped from the top-left.
class TabletFrame extends StatelessWidget {
  const TabletFrame({super.key, required this.image, this.semanticLabel});

  final String image;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final frame = AspectRatio(
      aspectRatio: 1.4,
      child: LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        return Container(
          decoration: BoxDecoration(
            gradient: _silver,
            borderRadius: BorderRadius.circular(w * .042),
            boxShadow: [
              BoxShadow(color: const Color(0x470B1220), spreadRadius: w * .003),
              ...Shadows.browser,
            ],
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(w * .042),
            border: Border.all(color: const Color(0xB3FFFFFF), width: w * .0025),
          ),
          padding: EdgeInsets.all(w * .008),
          child: Container(
            decoration: BoxDecoration(
              color: _bezel,
              borderRadius: BorderRadius.circular(w * .034),
            ),
            padding: EdgeInsets.all(w * .026),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(w * .012),
              child: Image.asset(
                image,
                fit: BoxFit.cover,
                alignment: Alignment.topLeft,
                filterQuality: FilterQuality.high,
                excludeFromSemantics: true,
              ),
            ),
          ),
        );
      }),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: frame);
    return Semantics(image: true, label: semanticLabel, child: ExcludeSemantics(child: frame));
  }
}

/// CSS-like 3D tilt: perspective [perspective] px, then rotateY, rotateX
/// (degrees), around the centre. Matches `transform: rotateY() rotateX()`
/// under a parent `perspective`.
class Tilt3D extends StatelessWidget {
  const Tilt3D({
    super.key,
    required this.child,
    this.rotateYDeg = 0,
    this.rotateXDeg = 0,
    this.perspective = 2000,
  });

  /// Parses "rotateY(-11deg) rotateX(4deg)" from content.
  factory Tilt3D.fromCss(String? css, {required Widget child}) {
    double pick(String axis) {
      final m = RegExp('rotate$axis\\((-?[\\d.]+)deg\\)').firstMatch(css ?? '');
      return m == null ? 0 : double.parse(m.group(1)!);
    }

    return Tilt3D(rotateYDeg: pick('Y'), rotateXDeg: pick('X'), child: child);
  }

  final Widget child;
  final double rotateYDeg;
  final double rotateXDeg;
  final double perspective;

  @override
  Widget build(BuildContext context) {
    final m = Matrix4.identity()
      ..setEntry(3, 2, -1 / perspective)
      ..rotateY(rotateYDeg * math.pi / 180)
      ..rotateX(rotateXDeg * math.pi / 180);
    return Transform(
      transform: m,
      alignment: Alignment.center,
      child: child,
    );
  }
}

/// Flat rotation in degrees (CSS `rotate`).
class Rotated extends StatelessWidget {
  const Rotated({super.key, required this.deg, required this.child});
  final double deg;
  final Widget child;

  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: deg * math.pi / 180,
        child: child,
      );
}
