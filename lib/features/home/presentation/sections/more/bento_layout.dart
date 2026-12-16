import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Row-packing grid, like CSS `grid-template-columns: repeat(n, 1fr)` with
/// `grid-column: span k` and default (non-dense) auto-placement: items are
/// placed left to right; an item that does not fit in what is left of the
/// row starts a new row. Every item in a row is stretched to the height of
/// the tallest one (`align-items: stretch`).
class BentoGrid extends MultiChildRenderObjectWidget {
  const BentoGrid({
    super.key,
    required this.columns,
    required this.spans,
    required this.gap,
    required super.children,
  }) : assert(spans.length == children.length);

  final int columns;

  /// Column span of each child, in order.
  final List<int> spans;
  final double gap;

  @override
  RenderBentoGrid createRenderObject(BuildContext context) =>
      RenderBentoGrid(columns: columns, spans: spans, gap: gap);

  @override
  void updateRenderObject(BuildContext context, RenderBentoGrid renderObject) {
    renderObject
      ..columns = columns
      ..spans = spans
      ..gap = gap;
  }
}

class _BentoParentData extends ContainerBoxParentData<RenderBox> {}

class RenderBentoGrid extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _BentoParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _BentoParentData> {
  RenderBentoGrid({
    required int columns,
    required List<int> spans,
    required double gap,
  })  : _columns = columns,
        _spans = spans,
        _gap = gap;

  int _columns;
  set columns(int v) {
    if (v == _columns) return;
    _columns = v;
    markNeedsLayout();
  }

  List<int> _spans;
  set spans(List<int> v) {
    if (listEquals(v, _spans)) return;
    _spans = v;
    markNeedsLayout();
  }

  double _gap;
  set gap(double v) {
    if (v == _gap) return;
    _gap = v;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _BentoParentData) {
      child.parentData = _BentoParentData();
    }
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final cols = math.max(1, _columns);
    final colW = math.max(0.0, (width - _gap * (cols - 1)) / cols);

    // Place children into rows.
    final rows = <List<(RenderBox, int, int)>>[]; // (child, col, span)
    var row = <(RenderBox, int, int)>[];
    var cursor = 0;
    var i = 0;
    var child = firstChild;
    while (child != null) {
      final span = (i < _spans.length ? _spans[i] : 1).clamp(1, cols);
      if (cursor + span > cols) {
        rows.add(row);
        row = [];
        cursor = 0;
      }
      row.add((child, cursor, span));
      cursor += span;
      child = childAfter(child);
      i++;
    }
    if (row.isNotEmpty) rows.add(row);

    var y = 0.0;
    for (var r = 0; r < rows.length; r++) {
      final items = rows[r];
      double itemW(int span) => colW * span + _gap * (span - 1);
      var rowH = 0.0;
      for (final (c, _, span) in items) {
        c.layout(BoxConstraints.tightFor(width: itemW(span)),
            parentUsesSize: true);
        rowH = math.max(rowH, c.size.height);
      }
      for (final (c, col, span) in items) {
        if (c.size.height != rowH) {
          c.layout(BoxConstraints.tightFor(width: itemW(span), height: rowH),
              parentUsesSize: true);
        }
        (c.parentData! as _BentoParentData).offset =
            Offset(col * (colW + _gap), y);
      }
      y += rowH;
      if (r < rows.length - 1) y += _gap;
    }
    size = constraints.constrain(Size(width, y));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// Lays [top] out at its natural height and pins [bottom] to the bottom of
/// the box (CSS `margin-top: auto` on the last flex item). With loose
/// constraints it simply stacks them, [gap] apart.
class PinBottom extends MultiChildRenderObjectWidget {
  PinBottom({
    super.key,
    required Widget top,
    required Widget bottom,
    required this.gap,
  }) : super(children: [top, bottom]);

  final double gap;

  @override
  RenderPinBottom createRenderObject(BuildContext context) =>
      RenderPinBottom(gap);

  @override
  void updateRenderObject(BuildContext context, RenderPinBottom renderObject) {
    renderObject.gap = gap;
  }
}

class RenderPinBottom extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _BentoParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _BentoParentData> {
  RenderPinBottom(this._gap);

  double _gap;
  set gap(double v) {
    if (v == _gap) return;
    _gap = v;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _BentoParentData) {
      child.parentData = _BentoParentData();
    }
  }

  @override
  void performLayout() {
    final top = firstChild!;
    final bottom = childAfter(top)!;
    final inner = BoxConstraints.tightFor(width: constraints.maxWidth);
    top.layout(inner, parentUsesSize: true);
    bottom.layout(inner, parentUsesSize: true);
    final natural = top.size.height + _gap + bottom.size.height;
    size = constraints.constrain(Size(constraints.maxWidth, natural));
    (top.parentData! as _BentoParentData).offset = Offset.zero;
    (bottom.parentData! as _BentoParentData).offset =
        Offset(0, math.max(top.size.height + _gap, size.height - bottom.size.height));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
