import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

import '../theme/app_theme.dart';

/// Reusable network image widget with disk caching, shimmer placeholder,
/// and a clean fallback icon when the URL is empty or fails to load.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    // Show fallback immediately if no URL was provided, otherwise load & cache.
    final Widget child = imageUrl.isEmpty
        ? _buildFallback(context)
        : CachedNetworkImage(
            imageUrl: imageUrl,
            width: width,
            height: height,
            fit: fit,
            placeholder: (context, _) => Shimmer.fromColors(
              baseColor: AppTheme.shimmerBaseColor,
              highlightColor: AppTheme.shimmerHighlightColor,
              child: Container(
                width: width,
                height: height,
                color: Colors.white,
              ),
            ),
            errorWidget: (context, _, _) => _buildFallback(context),
          );

    // Apply rounded corners only when borderRadius is specified.
    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: child,
      );
    }
    return child;
  }

  /// Placeholder shown when an image URL is missing or fails to load.
  Widget _buildFallback(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: AppTheme.imageBackground,
      alignment: Alignment.center,
      child: Icon(
        Icons.image_not_supported_outlined,
        size: 32,
        color: Theme.of(context).colorScheme.outline,
      ),
    );
  }
}
