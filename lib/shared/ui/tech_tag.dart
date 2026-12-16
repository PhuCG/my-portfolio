import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../features/home/data/content.dart';
import 'svg_icon.dart';

/// Technology pill: 1px `line` border, `bg` fill, 13px text, optional 13px
/// icon from `icons/tech/<slug>.svg`.
class TechTag extends StatelessWidget {
  const TechTag(this.label, {super.key, this.slug});

  /// Builds from a content tag: ["Label", "slug" | null], a String, or
  /// {"label","slug"}.
  factory TechTag.fromContent(Object tag) {
    if (tag is String) return TechTag(tag);
    if (tag is List) {
      return TechTag(tag[0] as String,
          slug: tag.length > 1 ? tag[1] as String? : null);
    }
    final m = (tag as Map).cast<String, dynamic>();
    return TechTag(
      (m['label'] ?? m['name']) as String,
      slug: m['slug'] as String?,
    );
  }

  final String label;
  final String? slug;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: C.bg,
        border: Border.all(color: C.line),
        borderRadius: BorderRadius.circular(Layout.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (slug != null) ...[
            SvgIcon(techIcon(slug!), size: 13, color: C.ink2),
            const SizedBox(width: 6),
          ],
          Text(label, style: T.meta(size: 13, color: C.ink2)),
        ],
      ),
    );
  }
}

/// Wrap of tech tags with the standard 6px gap.
class TechTagWrap extends StatelessWidget {
  const TechTagWrap(this.tags, {super.key});

  final List<dynamic> tags;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [for (final t in tags) TechTag.fromContent(t as Object)],
    );
  }
}
