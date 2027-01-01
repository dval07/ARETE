import 'package:material_ui/material_ui.dart';

/// Shows a bundled pixel-art asset without smoothing.
///
/// Always use [FilterQuality.none] so the art keeps hard pixel edges.
class PixelArt extends StatelessWidget {
  const PixelArt({
    super.key,
    required this.asset,
    this.height,
    this.width,
    this.fit = BoxFit.contain,
    this.semanticLabel,
  });

  final String asset;
  final double? height;
  final double? width;
  final BoxFit fit;

  /// Short description for screen readers. Leave null for decoration.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      asset,
      height: height,
      width: width,
      fit: fit,
      filterQuality: FilterQuality.none,
      gaplessPlayback: true,
      semanticLabel: semanticLabel,
      errorBuilder: (_, _, _) => SizedBox(
        height: height ?? 48,
        width: width ?? 48,
        child: const Icon(Icons.image_not_supported_outlined),
      ),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: image);
    return image;
  }
}
