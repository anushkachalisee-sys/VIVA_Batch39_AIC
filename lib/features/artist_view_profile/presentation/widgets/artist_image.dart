import 'package:flutter/material.dart';

/// Renders either a network image (`http://` / `https://`) or a local asset
/// image, falling back to [fallbackBuilder] when [path] is empty or fails to load.
class ArtistImage extends StatelessWidget {
  final String path;
  final BoxFit fit;
  final AlignmentGeometry alignment;
  final WidgetBuilder fallbackBuilder;

  const ArtistImage({
    super.key,
    required this.path,
    required this.fallbackBuilder,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
  });

  @override
  Widget build(BuildContext context) {
    final trimmed = path.trim();
    if (trimmed.isEmpty) {
      return fallbackBuilder(context);
    }

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return Image.network(
        trimmed,
        fit: fit,
        alignment: alignment,
        errorBuilder: (context, error, stackTrace) => fallbackBuilder(context),
      );
    }

    return Image.asset(
      trimmed,
      fit: fit,
      alignment: alignment,
      errorBuilder: (context, error, stackTrace) => fallbackBuilder(context),
    );
  }
}
