import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/tokens.dart';

/// Single-colour SVG icon (Simple Icons / Lucide), tinted with [color].
/// Decorative by default (excluded from semantics).
class SvgIcon extends StatelessWidget {
  const SvgIcon(this.asset,
      {super.key, this.size = 16, this.color = C.ink2, this.label});

  final String asset;
  final double size;
  final Color color;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final pic = SvgPicture.asset(
      asset,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      excludeFromSemantics: label == null,
      semanticsLabel: label,
    );
    return SizedBox(width: size, height: size, child: pic);
  }
}
