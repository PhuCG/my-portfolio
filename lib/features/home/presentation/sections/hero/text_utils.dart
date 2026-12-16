import 'package:flutter/material.dart';

/// Width of the "0" glyph in [style] (CSS `ch` unit).
double chWidth(BuildContext context, TextStyle style) {
  final tp = TextPainter(
    text: TextSpan(text: '0', style: style),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final w = tp.width;
  tp.dispose();
  return w;
}

/// Text with balanced lines (CSS `text-wrap: balance`): keeps the line count
/// it would have at full width but narrows the box so lines are even and no
/// word sits alone on the last line.
class BalancedText extends StatefulWidget {
  const BalancedText(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  State<BalancedText> createState() => _BalancedTextState();
}

class _BalancedTextState extends State<BalancedText> {
  @override
  void initState() {
    super.initState();
    // Re-measure once web fonts finish loading.
    PaintingBinding.instance.systemFonts.addListener(_fontsChanged);
  }

  void _fontsChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_fontsChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(builder: (context, c) {
      final max = c.maxWidth;
      var width = max;
      if (max.isFinite && max > 0) {
        final tp = TextPainter(
          text: TextSpan(text: widget.text, style: widget.style),
          textDirection: TextDirection.ltr,
          textScaler: scaler,
        );
        int lines(double w) {
          tp.layout(maxWidth: w);
          return tp.computeLineMetrics().length;
        }

        final n = lines(max);
        if (n > 1) {
          var lo = max / n;
          var hi = max;
          for (var i = 0; i < 14; i++) {
            final mid = (lo + hi) / 2;
            if (lines(mid) > n) {
              lo = mid;
            } else {
              hi = mid;
            }
          }
          width = (hi + 1).clamp(0, max).toDouble();
        }
        tp.dispose();
      }
      return Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        child: SizedBox(
          width: width,
          child: Text(widget.text, style: widget.style),
        ),
      );
    });
  }
}
