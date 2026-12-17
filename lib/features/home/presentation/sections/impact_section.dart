import 'dart:async';

import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../../../core/motion.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/ui/app_icon.dart';
import '../../../../shared/ui/reveal.dart';
import '../../../../shared/ui/section_shell.dart';
import '../../data/content.dart';
import 'hero/halo.dart';
import 'hero/text_utils.dart';

/// "After launch" band (HANDOFF §4.3): inverse background with two accent
/// halos, label, 4 numbers divided by `inverseLine` (2 × 2 at ≤ 980, one
/// column with horizontal rules at ≤ 600).
class ImpactSection extends StatelessWidget {
  const ImpactSection({super.key});

  static final _halos = [
    HaloSpec(
        rx: 820,
        ry: 420,
        fx: .12,
        fy: 0,
        color: C.accent.withValues(alpha: .38)),
    HaloSpec(
        rx: 700,
        ry: 360,
        fx: 1,
        fy: 1,
        color: C.accent.withValues(alpha: .22)),
  ];

  static const _pad = 28.0;
  static const _divider = BorderSide(color: C.inverseLine);

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final impact = site.m('impact');
    final items = impact.lm('items');
    final cells = [for (final it in items) Reveal(child: _ImpactItem(it))];

    // No right padding: like the wireframe, a wide number may run into the
    // gutter before the next divider (the text below is capped at 24ch).
    // Dividers are painted by an overlay row so they span the full row
    // height without IntrinsicHeight (which mis-measures the capped text).
    Widget row(List<int> idx) => Stack(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final i in idx)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                          i == idx.first ? 0 : _pad, 8, 0, 8),
                      child: cells[i],
                    ),
                  ),
              ],
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final i in idx)
                      Expanded(
                        child: i == idx.first
                            ? const SizedBox()
                            : const DecoratedBox(
                                decoration: BoxDecoration(
                                    border: Border(left: _divider)),
                              ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );

    final Widget grid;
    if (Bp.isSm(w)) {
      grid = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < cells.length; i++) ...[
            if (i > 0) const SizedBox(height: 36),
            Container(
              padding: EdgeInsets.only(
                  bottom: i == cells.length - 1 ? 0 : _pad),
              decoration: i == cells.length - 1
                  ? null
                  : const BoxDecoration(border: Border(bottom: _divider)),
              child: cells[i],
            ),
          ],
        ],
      );
    } else if (Bp.isLg(w)) {
      grid = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var r = 0; r * 2 < cells.length; r++) ...[
            if (r > 0) const SizedBox(height: 36),
            row([
              for (var i = r * 2; i < (r * 2 + 2).clamp(0, cells.length); i++)
                i
            ]),
          ],
        ],
      );
    } else {
      grid = row([for (var i = 0; i < cells.length; i++) i]);
    }

    return CustomPaint(
      painter: HaloPainter(_halos, background: C.inverse),
      child: SectionShell(
        padTop: 72,
        padBottom: 72,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              impact.s('label').toUpperCase(),
              style: T.style(15.5,
                  height: 1.55, trackingEm: .08, color: C.accentOnDark),
            ),
            const SizedBox(height: 28),
            grid,
          ],
        ),
      ),
    );
  }
}

class _ImpactItem extends StatelessWidget {
  const _ImpactItem(this.data);
  final Json data;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final desc = T.style(15.5, height: 1.55, color: C.inverseInk2);
    final value = data.s('value');
    final suffix = data.so('suffix') ?? '';
    final target = data.b('countUp') ? int.tryParse(value) : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: '$value$suffix',
          child: ExcludeSemantics(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: target == null
                  ? _Number(value: value, suffix: suffix, w: w)
                  : _CountUp(target: target, suffix: suffix, w: w),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: chWidth(context, desc) * 24),
          child: Text(data.s('label'), style: desc),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            AppIcon(data.s('icon'), size: 22),
            const SizedBox(width: 8),
            Flexible(
              child: Text(data.s('source'),
                  style: T.style(13, height: 1.4, color: C.inverseInk3)),
            ),
          ],
        ),
      ],
    );
  }
}

/// Big number; the suffix and any "→" are drawn in `accentOnDark`.
class _Number extends StatelessWidget {
  const _Number({required this.value, required this.suffix, required this.w});
  final String value;
  final String suffix;
  final double w;

  @override
  Widget build(BuildContext context) {
    final accent = T.impactNumber(w, color: C.accentOnDark);
    final parts = value.split('→');
    return Text.rich(
      TextSpan(children: [
        for (var i = 0; i < parts.length; i++) ...[
          if (i > 0) TextSpan(text: '→', style: accent),
          TextSpan(text: parts[i]),
        ],
        if (suffix.isNotEmpty) TextSpan(text: suffix, style: accent),
      ]),
      style: T.impactNumber(w),
      maxLines: 1,
      softWrap: false,
    );
  }
}

/// Counts 0 → [target] over 1.1 s (ease-out) once, when 8% of it is in view.
/// Shows the final value immediately with reduced motion.
class _CountUp extends StatefulWidget {
  const _CountUp({required this.target, required this.suffix, required this.w});
  final int target;
  final String suffix;
  final double w;

  @override
  State<_CountUp> createState() => _CountUpState();
}

class _CountUpState extends State<_CountUp>
    with SingleTickerProviderStateMixin {
  final _key = UniqueKey();
  late final AnimationController _c;
  bool _started = false;
  Timer? _safety;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    // Safety net (like Reveal): if it is on screen after 1.2 s but no
    // visibility callback arrived, count anyway.
    _safety = Timer(const Duration(milliseconds: 1200), () {
      if (!mounted || _started) return;
      final box = context.findRenderObject() as RenderBox?;
      if (box == null || !box.attached) return;
      final top = box.localToGlobal(Offset.zero).dy;
      final h = MediaQuery.sizeOf(context).height;
      if (top < h && top + box.size.height > 0) _start();
    });
  }

  void _start() {
    if (_started) return;
    _started = true;
    _c.forward();
  }

  @override
  void dispose() {
    _safety?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (reducedMotion(context)) {
      return _Number(
          value: '${widget.target}', suffix: widget.suffix, w: widget.w);
    }
    return VisibilityDetector(
      key: _key,
      onVisibilityChanged: (info) {
        if (info.visibleFraction >= .08) _start();
      },
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = Curves.easeOutCubic.transform(_c.value);
          return _Number(
            value: '${(widget.target * t).round()}',
            suffix: widget.suffix,
            w: widget.w,
          );
        },
      ),
    );
  }
}
