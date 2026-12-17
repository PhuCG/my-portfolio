import 'package:flutter/material.dart';

import 'tokens.dart';

abstract final class AppTheme {
  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: T.family,
      scaffoldBackgroundColor: C.bg,
      colorScheme: const ColorScheme.light(
        primary: C.accent,
        onPrimary: Colors.white,
        secondary: C.accentInk,
        surface: C.surface,
        onSurface: C.ink,
      ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      focusColor: Colors.transparent,
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: T.family,
        bodyColor: C.ink,
        displayColor: C.ink,
      ),
      textSelectionTheme: const TextSelectionThemeData(
        selectionColor: C.accentSoft,
      ),
    );
  }
}
