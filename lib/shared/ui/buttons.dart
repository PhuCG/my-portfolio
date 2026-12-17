import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../features/home/data/content.dart';
import 'interactive.dart';
import 'links.dart';
import 'svg_icon.dart';

enum PillVariant {
  /// Accent fill, white text, accent shadow.
  primary,

  /// 1px ink border on light backgrounds.
  outline,

  /// Light fill on `inverse` (contact block).
  primaryOnDark,

  /// 1px light border on `inverse`.
  outlineOnDark,
}

/// Pill button (HANDOFF §3): height 50 (header 38), padding 24, 16/500,
/// lifts 1px on hover (200 ms), focus ring.
///
/// Give [url] for links (rendered as a real anchor) or [onTap] for in-page
/// actions such as scrolling.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    this.variant = PillVariant.primary,
    this.onTap,
    this.url,
    this.icon,
    this.compact = false,
    this.focusColor,
  }) : assert(onTap != null || url != null);

  final String label;
  final PillVariant variant;
  final VoidCallback? onTap;
  final String? url;

  /// UI icon name, e.g. "arrow-right" (shown after the label).
  final String? icon;

  /// Header size (38).
  final bool compact;

  /// Overrides the focus ring colour (use C.inverseInk on dark blocks).
  final Color? focusColor;

  @override
  Widget build(BuildContext context) {
    if (url != null) {
      return ExternalLink(
        url: url!,
        builder: (ctx, open) => _button(open, isLink: true),
      );
    }
    return _button(onTap);
  }

  Widget _button(VoidCallback? tap, {bool isLink = false}) {
    final (bg, fg, border, shadow, ring) = switch (variant) {
      PillVariant.primary => (
        C.accent,
        Colors.white,
        null,
        Shadows.primaryButton,
        C.accent,
      ),
      PillVariant.outline => (
        Colors.transparent,
        C.ink,
        C.ink,
        const <BoxShadow>[],
        C.accent,
      ),
      PillVariant.primaryOnDark => (
        C.inverseInk,
        C.inverse,
        null,
        const <BoxShadow>[],
        C.inverseInk,
      ),
      PillVariant.outlineOnDark => (
        Colors.transparent,
        C.inverseInk,
        C.inverseInk2,
        const <BoxShadow>[],
        C.inverseInk,
      ),
    };
    final h = compact ? 38.0 : 50.0;
    return Interactive(
      onTap: tap,
      focusColor: focusColor ?? ring,
      isButton: !isLink,
      builder: (ctx, hovered) => Lift(
        lifted: hovered,
        dy: 1,
        duration: Motion.button,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Container(
              height: h,
              padding: EdgeInsets.symmetric(horizontal: compact ? 16 : 24),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(Layout.radiusPill),
                border: border == null ? null : Border.all(color: border),
                boxShadow: shadow,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: T.style(compact ? 14 : 16, weight: 500, color: fg),
                  ),
                  if (icon != null) ...[
                    const SizedBox(width: 8),
                    SvgIcon(uiIcon(icon!), size: compact ? 14 : 16, color: fg),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Inline text link with an "arrow-up-right" icon, accentInk colour.
class ArrowLink extends StatelessWidget {
  const ArrowLink({super.key, required this.label, required this.url});
  final String label;
  final String url;

  @override
  Widget build(BuildContext context) {
    return ExternalLink(
      url: url,
      builder: (ctx, open) => Interactive(
        onTap: open,
        isButton: false,
        radius: 4,
        builder: (ctx, hovered) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: T
                      .meta(size: 14.5, weight: 500, color: C.accentInk)
                      .copyWith(
                        decoration: hovered
                            ? TextDecoration.underline
                            : TextDecoration.none,
                        decorationColor: C.accentInk,
                      ),
                ),
              ),
              const SizedBox(width: 4),
              SvgIcon(uiIcon('arrow-up-right'), size: 15, color: C.accentInk),
            ],
          ),
        ),
      ),
    );
  }
}
