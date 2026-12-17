import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/ui/buttons.dart';
import '../../../../shared/ui/interactive.dart';
import '../../../../shared/ui/section_shell.dart';
import '../../data/content.dart';
import '../page_nav.dart';

/// Header (HANDOFF §4.1): sticky 64px bar, `bg` 88% + blur 10, 1px bottom
/// border; brand mark + name; 4 scroll links (hidden ≤ 980, no hamburger)
/// and an outline "Get in touch" button.
class HeaderBar extends StatelessWidget {
  const HeaderBar({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final header = site.m('header');
    final cta = header.m('cta');

    // No backdrop blur: on the web it re-blurs the page under the bar on
    // every scrolled frame. A near-opaque fill looks the same at rest.
    return RepaintBoundary(
      child: DecoratedBox(
          decoration: BoxDecoration(
            color: C.bg.withValues(alpha: .96),
            border: const Border(bottom: BorderSide(color: C.line)),
          ),
          child: SectionShell(
            padTop: 0,
            padBottom: 0,
            child: SizedBox(
              height: Layout.headerHeight - 1,
              child: Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: _Brand(header.s('brand')),
                    ),
                  ),
                  const SizedBox(width: 16),
                  if (!Bp.isLg(w))
                    for (final n in header.lm('nav')) ...[
                      _NavLink(label: n.s('label'), target: n.s('target')),
                      const SizedBox(width: 28),
                    ],
                  // PillButton applies minHeight 44 after its 38px height, so a
                  // tight 38 keeps the header size from the spec.
                  SizedBox(
                    height: 38,
                    child: PillButton(
                      label: cta.s('label'),
                      variant: PillVariant.outline,
                      compact: true,
                      onTap: () => PageNav.scrollTo(context, cta.s('target')),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand(this.name);
  final String name;

  @override
  Widget build(BuildContext context) {
    return Interactive(
      onTap: () => PageNav.scrollTo(context, 'hero'),
      isButton: false,
      radius: 4,
      builder: (ctx, _) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: C.accent,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: T.style(17, weight: 500),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({required this.label, required this.target});
  final String label;
  final String target;

  @override
  Widget build(BuildContext context) {
    return Interactive(
      onTap: () => PageNav.scrollTo(context, target),
      isButton: false,
      radius: 4,
      builder: (ctx, hovered) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Text(
          label,
          style: T.style(15, color: hovered ? C.ink : C.ink2),
        ),
      ),
    );
  }
}
