import 'package:flutter/widgets.dart';

import 'motion_query_stub.dart'
    if (dart.library.js_interop) 'motion_query_web.dart';

/// True when the visitor asked for reduced motion (OS setting or Flutter
/// accessibility flag). Every animation on the page must check this.
bool reducedMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) == true ||
    platformPrefersReducedMotion();
