import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// A page block: full-width background, centred content column (max 1160,
/// gutter 24) and the standard vertical padding (104 / 72 at ≤ 980).
class SectionShell extends StatelessWidget {
  const SectionShell({
    super.key,
    required this.child,
    this.color,
    this.decoration,
    this.padTop,
    this.padBottom,
    this.maxWidth = Layout.maxWidth,
  });

  final Widget child;
  final Color? color;
  final Decoration? decoration;

  /// Outer width of the column *including* the gutters, like the
  /// wireframe's `.wrap` (1160 → 1112 of content).
  final double? padTop;
  final double? padBottom;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final pad = Layout.sectionPadY(w);
    return Container(
      width: double.infinity,
      color: decoration == null ? color : null,
      decoration: decoration,
      padding: EdgeInsets.fromLTRB(
          Layout.gutter, padTop ?? pad, Layout.gutter, padBottom ?? pad),
      child: Center(
        child: ConstrainedBox(
          constraints:
              BoxConstraints(maxWidth: maxWidth - Layout.gutter * 2),
          child: child,
        ),
      ),
    );
  }
}

/// Width of the content column for the current viewport.
double contentWidth(BuildContext context) {
  final w = MediaQuery.sizeOf(context).width - Layout.gutter * 2;
  return w.clamp(0, Layout.maxWidth - Layout.gutter * 2).toDouble();
}
