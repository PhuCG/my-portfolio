import 'package:flutter/widgets.dart';

/// Headline with balanced lines (CSS `text-wrap: balance`, HANDOFF §3:
/// "Tiêu đề cân dòng"): keeps the line count the available width gives, but
/// narrows the box as far as possible so no line is left with a lone word.
class BalancedText extends StatelessWidget {
  const BalancedText(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final dir = Directionality.of(context);
    return LayoutBuilder(
      builder: (context, c) {
        final max = c.maxWidth;
        if (!max.isFinite) return Text(text, style: style);
        final tp = TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: dir,
          textScaler: scaler,
        );
        int lines(double w) {
          tp.layout(maxWidth: w);
          return tp.computeLineMetrics().length;
        }

        final target = lines(max);
        var width = max;
        if (target > 1) {
          var lo = 0.0;
          var hi = max;
          while (hi - lo > 1) {
            final mid = (lo + hi) / 2;
            if (lines(mid) > target) {
              lo = mid;
            } else {
              hi = mid;
            }
          }
          width = hi.ceilToDouble().clamp(0, max).toDouble();
        }
        tp.dispose();
        return Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          child: SizedBox(width: width, child: Text(text, style: style)),
        );
      },
    );
  }
}
