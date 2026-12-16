import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../core/theme/tokens.dart';
import '../../../../../shared/ui/svg_icon.dart';
import '../../../data/content.dart';

/// Upper-case small label (`.lbl` in the wireframe: 12px, +0.08em, ink3).
Text smallLabel(String text, {Color color = C.ink3, int weight = 400}) =>
    Text(
      text.toUpperCase(),
      style: T.label(color: color, weight: weight).copyWith(height: 1.55),
    );

/// Simple equal-width grid: [columns] per row, [gap] between cells and rows.
/// Cells in a row share the tallest cell's height when [stretch] is set.
class EqualGrid extends StatelessWidget {
  const EqualGrid({
    super.key,
    required this.columns,
    required this.children,
    this.gap = 16,
    this.rowGap,
    this.stretch = false,
  });

  final int columns;
  final double gap;
  final double? rowGap;
  final bool stretch;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += columns) {
      final cells = <Widget>[];
      for (var j = 0; j < columns; j++) {
        if (j > 0) cells.add(SizedBox(width: gap));
        final k = i + j;
        cells.add(Expanded(
            child: k < children.length ? children[k] : const SizedBox()));
      }
      Widget row = Row(
        crossAxisAlignment:
            stretch ? CrossAxisAlignment.stretch : CrossAxisAlignment.start,
        children: cells,
      );
      if (stretch) row = IntrinsicHeight(child: row);
      if (rows.isNotEmpty) rows.add(SizedBox(height: rowGap ?? gap));
      rows.add(row);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}

/// Number illustration under the stage (`viz`): bordered box, label / note
/// row, then a system map, an area chart or before/after bars.
class VizBox extends StatelessWidget {
  const VizBox(this.viz, {super.key});

  final Json viz;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final Widget body = switch (viz.s('type')) {
      'system-map' => _SystemMap(viz, compact: Bp.isSm(w)),
      'area-chart' => _AreaChart(viz),
      'bars' => _Bars(viz),
      _ => const SizedBox(),
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        border: Border.all(color: C.line),
        borderRadius: BorderRadius.circular(Layout.radiusStage),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: smallLabel(viz.s('label'))),
              const SizedBox(width: 12),
              Flexible(child: smallLabel(viz.s('note'))),
            ],
          ),
          const SizedBox(height: 10),
          body,
        ],
      ),
    );
  }
}

class _SystemMap extends StatelessWidget {
  const _SystemMap(this.viz, {required this.compact});
  final Json viz;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final nodes = viz.lm('nodes');
    return EqualGrid(
      columns: compact ? 2 : 5,
      gap: 8,
      stretch: true,
      children: [
        for (final n in nodes)
          Container(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 9),
            decoration: BoxDecoration(
              color: C.accentSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Opacity(
                  opacity: .8,
                  child: SvgIcon(techIcon(n.s('icon')), size: 16, color: C.ink),
                ),
                const SizedBox(height: 4),
                Text(n.s('name'),
                    style: T.style(13.5, weight: 500, height: 1.2)),
                const SizedBox(height: 4),
                Text(n.s('layer'), style: T.meta(size: 12, color: C.ink3)),
              ],
            ),
          ),
      ],
    );
  }
}

class _Bars extends StatelessWidget {
  const _Bars(this.viz);
  final Json viz;

  @override
  Widget build(BuildContext context) {
    final rows = (viz['rows'] as List).cast<List>();
    final maxV = rows.fold<num>(0, (m, r) => math.max(m, r[1] as num));
    return Column(
      children: [
        for (final r in rows)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 64,
                  child: Text(r[0] as String,
                      style: T.meta(size: 13.5, color: C.ink2)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: maxV == 0 ? 0 : (r[1] as num) / maxV,
                      child: Container(
                        height: 14,
                        decoration: BoxDecoration(
                          color: r[2] == true ? C.accent : C.line,
                          borderRadius:
                              BorderRadius.circular(Layout.radiusPill),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 40,
                  child: Text(
                    '${r[1]}',
                    textAlign: TextAlign.right,
                    style: T.meta(size: 13.5, weight: 500, color: C.ink),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _AreaChart extends StatelessWidget {
  const _AreaChart(this.viz);
  final Json viz;

  @override
  Widget build(BuildContext context) {
    final pts = [
      for (final p in (viz['points'] as List).cast<List>())
        Offset((p[0] as num).toDouble(), (p[1] as num).toDouble()),
    ];
    return Semantics(
      image: true,
      label: viz.s('alt'),
      child: ExcludeSemantics(
        child: LayoutBuilder(builder: (context, c) {
          // Wireframe viewBox is 520 × 120; keep a readable minimum height
          // on phones since labels keep their pixel size.
          final h = math.max(c.maxWidth * 120 / 520, 96.0);
          return SizedBox(
            width: c.maxWidth,
            height: h,
            child: CustomPaint(
              painter: _AreaChartPainter(
                points: pts,
                axis: viz.ls('axis'),
                marker: viz.so('marker'),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _AreaChartPainter extends CustomPainter {
  _AreaChartPainter({required this.points, required this.axis, this.marker});

  final List<Offset> points;
  final List<String> axis;
  final String? marker;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    const top = 10.0;
    final base = size.height - 16;
    Offset map(Offset p) =>
        Offset(p.dx * size.width, base - p.dy * (base - top));

    final line = Path()..moveTo(map(points.first).dx, map(points.first).dy);
    for (final p in points.skip(1)) {
      final m = map(p);
      line.lineTo(m.dx, m.dy);
    }
    final area = Path.from(line)
      ..lineTo(map(points.last).dx, base + 4)
      ..lineTo(map(points.first).dx, base + 4)
      ..close();

    final fillRect = Rect.fromLTRB(0, top, size.width, base + 4);
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [C.accent.withValues(alpha: .35), C.accent.withValues(alpha: 0)],
        ).createShader(fillRect),
    );
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round
        ..color = C.accent,
    );

    // Peak: filled dot at the highest point.
    final peak = points.reduce((a, b) => b.dy > a.dy ? b : a);
    canvas.drawCircle(map(peak), 4.5, Paint()..color = C.accent);

    // Launch marker: hollow dot where the curve leaves zero (middle of the
    // first rising segment), with its label to the upper left.
    if (marker != null) {
      var i = 1;
      while (i < points.length && points[i].dy <= points[i - 1].dy) {
        i++;
      }
      if (i < points.length) {
        final a = points[i - 1], b = points[i];
        final m = map(Offset.lerp(a, b, .5)!);
        canvas.drawCircle(m, 3.5, Paint()..color = C.surface);
        canvas.drawCircle(
          m,
          3.5,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = C.accent,
        );
        final tp = _text(marker!, 11);
        tp.paint(canvas, Offset(m.dx - 6 - tp.width, m.dy - 12 - tp.height));
      }
    }

    // Axis labels, evenly spaced from the left edge.
    for (var k = 0; k < axis.length; k++) {
      final tp = _text(axis[k], 10);
      tp.paint(canvas,
          Offset(size.width * k / axis.length, size.height - tp.height));
    }
  }

  TextPainter _text(String s, double size) => TextPainter(
        text: TextSpan(text: s, style: T.style(size, color: C.ink3, height: 1.2)),
        textDirection: TextDirection.ltr,
      )..layout();

  @override
  bool shouldRepaint(_AreaChartPainter old) =>
      old.points != points || old.axis != axis || old.marker != marker;
}
