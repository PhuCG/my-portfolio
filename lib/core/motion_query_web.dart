import 'package:web/web.dart' as web;

bool? _cache;

bool platformPrefersReducedMotion() => _cache ??=
    web.window.matchMedia('(prefers-reduced-motion: reduce)').matches;
