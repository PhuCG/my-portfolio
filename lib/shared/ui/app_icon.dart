import 'package:flutter/material.dart';

/// App icon: rounded 22% of the side, thin rgba(15,23,42,.08) outline.
/// Decorative (the name is always shown next to it).
class AppIcon extends StatelessWidget {
  const AppIcon(this.asset, {super.key, this.size = 42, this.ring});

  final String asset;
  final double size;

  /// Optional outer ring (e.g. 2px white when icons overlap).
  final Color? ring;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(size * 0.22);
    final img = ClipRRect(
      borderRadius: r,
      child: Image.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        excludeFromSemantics: true,
      ),
    );
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: r,
          boxShadow: ring == null
              ? null
              : [BoxShadow(color: ring!, spreadRadius: 2)],
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: r,
          border: Border.all(color: const Color(0x140F172A)),
        ),
        child: img,
      ),
    );
  }
}

/// Letter tile used when a product has no icon (`monogram`).
class Monogram extends StatelessWidget {
  const Monogram(this.text,
      {super.key,
      this.size = 42,
      this.background = const Color(0xFFE8EDFF),
      this.color = const Color(0xFF1E3FCC)});

  final String text;
  final double size;
  final Color background;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(size * 0.22),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontFamily: 'Host Grotesk',
            fontSize: size * 0.4,
            fontWeight: FontWeight.w500,
            fontVariations: const [FontVariation.weight(500)],
            color: color,
          ),
        ),
      ),
    );
  }
}
