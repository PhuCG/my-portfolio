import 'package:flutter/widgets.dart';

import '../../../core/motion.dart';
import '../../../core/theme/tokens.dart';

/// Anchors of the page blocks. Targets in content.json (`header.nav[].target`,
/// `cta.target`) are these ids: hero, work, approach, path (experience),
/// about, contact.
class PageNav extends InheritedWidget {
  const PageNav({
    super.key,
    required this.keys,
    required this.controller,
    required super.child,
  });

  final Map<String, GlobalKey> keys;
  final ScrollController controller;

  static PageNav of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PageNav>()!;

  /// Smooth-scrolls so block [id] starts just under the sticky header.
  static void scrollTo(BuildContext context, String id) {
    final nav = of(context);
    final ctx = nav.keys[id]?.currentContext;
    if (ctx == null) return;
    final box = ctx.findRenderObject() as RenderBox;
    final scrollBox =
        nav.controller.position.context.storageContext.findRenderObject()
            as RenderBox;
    final y = box.localToGlobal(Offset.zero, ancestor: scrollBox).dy +
        nav.controller.offset -
        Layout.headerHeight;
    final target = y.clamp(0.0, nav.controller.position.maxScrollExtent);
    if (reducedMotion(context)) {
      nav.controller.jumpTo(target);
    } else {
      nav.controller.animateTo(target,
          duration: const Duration(milliseconds: 650), curve: Motion.ease);
    }
  }

  @override
  bool updateShouldNotify(PageNav old) => false;
}
