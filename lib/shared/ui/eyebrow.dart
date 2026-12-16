import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// Eyebrow: 6px accent dot + upper-case 13/500 label, +0.08em.
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.onDark = false});

  final String text;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: onDark ? C.accentOnDark : C.accent,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            text.toUpperCase(),
            style: T.eyebrow(color: onDark ? C.accentOnDark : C.accentInk),
          ),
        ),
      ],
    );
  }
}
