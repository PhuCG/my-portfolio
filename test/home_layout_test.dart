// Pumps the whole page at the widths the spec lists and fails on any layout
// exception (RenderFlex overflow, unbounded constraints, missing asset…).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/features/home/presentation/home_view.dart';
import 'package:visibility_detector/visibility_detector.dart';

Future<void> _loadFont() async {
  final bytes = File('assets/portfolio/fonts/HostGrotesk-Variable.ttf')
      .readAsBytesSync();
  final loader = FontLoader('Host Grotesk')
    ..addFont(Future.value(ByteData.view(bytes.buffer)));
  await loader.load();
}

void main() {
  setUpAll(() async {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    await _loadFont();
  });

  for (final width in [320.0, 375.0, 768.0, 980.0, 1440.0, 1920.0]) {
    testWidgets('home lays out without errors at $width', (tester) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const HomeView()),
      );
      // Let reveals, count-ups and marquees run for a while.
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      // Scroll through the page so every block lays out on screen.
      final scrollable = find.byType(Scrollable).first;
      for (var i = 0; i < 40; i++) {
        await tester.drag(scrollable, const Offset(0, -600));
        await tester.pump(const Duration(milliseconds: 200));
      }
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);

      // Dispose the tree so periodic tickers/timers stop.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    });
  }
}
