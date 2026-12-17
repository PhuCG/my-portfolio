import 'package:flutter/widgets.dart';

/// An asset image decoded at the size it is drawn (× device pixel ratio)
/// instead of its full resolution: a 1080×2340 capture shown 280 px wide
/// decodes to about 560 px. Smaller textures upload faster and are cheaper
/// to draw on every scrolled frame. [coverAspect] (width / height of the
/// source) lets a BoxFit.cover image size itself from the box height when
/// the box is taller than the image.
class FitImage extends StatelessWidget {
  const FitImage(
    this.asset, {
    super.key,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.width,
    this.height,
    this.coverAspect,
    this.semanticLabel,
  });

  final String asset;
  final BoxFit fit;
  final AlignmentGeometry alignment;
  final double? width;
  final double? height;
  final double? coverAspect;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, c) {
        var w = width ?? (c.maxWidth.isFinite ? c.maxWidth : 0);
        final h = height ?? (c.maxHeight.isFinite ? c.maxHeight : 0);
        if (coverAspect != null && h * coverAspect! > w) w = h * coverAspect!;
        // Round up to 128 px steps so resizing the window rarely re-decodes.
        final px = w <= 0 ? null : ((w * dpr / 128).ceil() * 128);
        return Image(
          image: px == null
              ? AssetImage(asset)
              : ResizeImage(
                  AssetImage(asset),
                  width: px,
                  policy: ResizeImagePolicy.fit,
                ),
          width: width,
          height: height,
          fit: fit,
          alignment: alignment,
          filterQuality: FilterQuality.medium,
          semanticLabel: semanticLabel,
          excludeFromSemantics: semanticLabel == null,
          gaplessPlayback: true,
        );
      },
    );
  }
}
