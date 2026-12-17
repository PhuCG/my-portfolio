import 'package:flutter/material.dart';

/// Midnight Cobalt palette (HANDOFF §3). Use only these colours on the page,
/// except each project's `visual.stageColor`.
abstract final class C {
  static const bg = Color(0xFFFAFAF7);
  static const surface = Color(0xFFFFFFFF);
  static const bgAlt = Color(0xFFF1EFEA);
  static const ink = Color(0xFF0F172A);
  static const ink2 = Color(0xFF3D4657);
  static const ink3 = Color(0xFF5F6B7E);
  static const line = Color(0xFFE3DFD6);
  static const accent = Color(0xFF2952F5);
  static const accentInk = Color(0xFF1E3FCC);
  static const accentSoft = Color(0xFFE8EDFF);
  static const inverse = Color(0xFF0B1220);
  static const inverseInk = Color(0xFFF4F6FA);
  static const inverseInk2 = Color(0xFFB6C0D0);
  static const inverseInk3 = Color(0xFF8492A8);
  static const inverseLine = Color(0xFF212C42);
  static const accentOnDark = Color(0xFF8FA6FF);

  /// Parses "#RRGGBB" from content (stage colours, status bars).
  static Color hex(String v) =>
      Color(int.parse(v.replaceFirst('#', ''), radix: 16) | 0xFF000000);
}

/// Breakpoints and layout constants (HANDOFF §3).
abstract final class Bp {
  /// ≤ 980: single-column layouts, header links hidden.
  static const lg = 980.0;

  /// ≤ 600: compact grids.
  static const sm = 600.0;

  /// ≤ 560: mobile type scale.
  static const type = 560.0;

  static bool isLg(double w) => w <= lg;
  static bool isSm(double w) => w <= sm;
}

abstract final class Layout {
  static const maxWidth = 1160.0;
  static const gutter = 24.0;
  static const headerHeight = 64.0;
  static double sectionPadY(double w) => w <= Bp.lg ? 72 : 104;

  static const radiusCard = 12.0;
  static const radiusStage = 10.0;
  static const radiusPill = 999.0;
}

abstract final class Shadows {
  static const browser = [
    BoxShadow(color: Color(0x0F0B1220), offset: Offset(0, 1), blurRadius: 1),
    BoxShadow(
        color: Color(0x1A0B1220),
        offset: Offset(0, 6),
        blurRadius: 12,
        spreadRadius: -4),
    BoxShadow(
        color: Color(0x420B1220),
        offset: Offset(0, 22),
        blurRadius: 40,
        spreadRadius: -14),
    BoxShadow(
        color: Color(0x660B1220),
        offset: Offset(0, 52),
        blurRadius: 90,
        spreadRadius: -30),
  ];

  /// Includes a leftward layer so the phone prints onto the frame behind it.
  static const phone = [
    BoxShadow(color: Color(0x400B1220), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(
        color: Color(0x4D0B1220),
        offset: Offset(0, 10),
        blurRadius: 20,
        spreadRadius: -6),
    BoxShadow(
        color: Color(0x800B1220),
        offset: Offset(-26, 30),
        blurRadius: 50,
        spreadRadius: -18),
    BoxShadow(
        color: Color(0x8C0B1220),
        offset: Offset(0, 60),
        blurRadius: 90,
        spreadRadius: -30),
  ];

  static const chip = [
    BoxShadow(
        color: Color(0x730B1220),
        offset: Offset(0, 16),
        blurRadius: 30,
        spreadRadius: -18),
  ];

  static const cardHover = [
    BoxShadow(
        color: Color(0x400B1220),
        offset: Offset(0, 18),
        blurRadius: 36,
        spreadRadius: -20),
  ];

  static const primaryButton = [
    BoxShadow(
        color: C.accent,
        offset: Offset(0, 10),
        blurRadius: 24,
        spreadRadius: -12),
  ];
}

/// Type scale (HANDOFF §3, "Chữ"). Host Grotesk is variable: weight is set
/// through [FontVariation] as well as [FontWeight].
abstract final class T {
  static const family = 'Host Grotesk';

  /// Linear interpolation between the mobile value (≤ 560) and the desktop
  /// value (≥ 1160).
  static double fluid(double w, double mobile, double desktop) {
    if (w <= Bp.type) return mobile;
    if (w >= Layout.maxWidth) return desktop;
    return mobile + (desktop - mobile) * (w - Bp.type) / (Layout.maxWidth - Bp.type);
  }

  /// Steps at 560 (non-fluid roles).
  static double step(double w, double mobile, double desktop) =>
      w <= Bp.type ? mobile : desktop;

  static TextStyle style(
    double size, {
    int weight = 400,
    double? height,
    double trackingEm = 0,
    Color color = C.ink,
  }) =>
      TextStyle(
        fontFamily: family,
        fontSize: size,
        fontWeight: FontWeight.values[(weight ~/ 100) - 1],
        fontVariations: [FontVariation.weight(weight.toDouble())],
        height: height,
        letterSpacing: size * trackingEm,
        color: color,
      );

  static TextStyle h1(double w) =>
      style(fluid(w, 38, 68), weight: 500, height: 1.02, trackingEm: -0.03);
  static TextStyle h2(double w) =>
      style(fluid(w, 30, 48), weight: 500, height: 1.08, trackingEm: -0.02);
  static TextStyle impactNumber(double w, {Color color = C.inverseInk}) =>
      style(fluid(w, 44, 76),
          weight: 500, height: 1, trackingEm: -0.04, color: color);
  static TextStyle h3Featured(double w) =>
      style(step(w, 26, 30), weight: 500, height: 1.25, trackingEm: -0.02);
  static TextStyle h3(double w) =>
      style(22, weight: 500, height: 1.25, trackingEm: -0.02);
  static TextStyle factNumber(double w) =>
      style(step(w, 26, 30), weight: 500, height: 1.1, trackingEm: -0.02);
  static TextStyle bigNumber(double w) =>
      style(step(w, 32, 40), weight: 500, height: 1, trackingEm: -0.03);
  static TextStyle lead(double w, {Color color = C.ink2}) =>
      style(step(w, 17, 19), height: 1.55, color: color);
  static TextStyle body(double w, {Color color = C.ink2}) =>
      style(step(w, 16, 17), height: 1.55, color: color);

  /// Upper-case label, +0.08em. Pass already upper-cased text or use
  /// [upper].
  static TextStyle eyebrow({Color color = C.accentInk}) =>
      style(13, weight: 500, trackingEm: 0.08, color: color);
  static TextStyle label({Color color = C.ink3, int weight = 500}) =>
      style(12, weight: weight, trackingEm: 0.08, color: color);
  static TextStyle meta(
          {double size = 14, Color color = C.ink3, int weight = 400}) =>
      style(size, weight: weight, height: 1.4, color: color);

  static String upper(String s) => s.toUpperCase();
}

abstract final class Motion {
  static const ease = Cubic(.2, .7, .2, 1);
  static const reveal = Duration(milliseconds: 700);
  static const lift = Duration(milliseconds: 500);
  static const button = Duration(milliseconds: 200);
  static const card = Duration(milliseconds: 300);
}
