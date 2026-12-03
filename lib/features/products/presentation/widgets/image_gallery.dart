import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_network_image.dart';

/// Swipeable product image gallery with page indicator dots and Hero support.
/// Swipeable product image gallery with page indicator dots and Hero animation.
class ImageGallery extends StatefulWidget {
  const ImageGallery({
    super.key,
    required this.productId,
    required this.images,
    this.height = 300,
    this.borderRadius,
  });

  final int productId;
  final List<String> images;
  final double height;
  final BorderRadius? borderRadius;

  @override
  State<ImageGallery> createState() => _ImageGalleryState();
}

class _ImageGalleryState extends State<ImageGallery> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    final theme = Theme.of(context);

    // Render a placeholder box if the product has no images at all.
    if (images.isEmpty) {
      return Container(
        height: widget.height,
        decoration: BoxDecoration(
          color: AppTheme.imageBackground,
          borderRadius: widget.borderRadius,
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 48,
          color: theme.colorScheme.outline,
        ),
      );
    }

    return ClipRRect(
      borderRadius: widget.borderRadius ?? BorderRadius.zero,
      child: Container(
        height: widget.height,
        color: AppTheme.imageBackground,
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: images.length,
            onPageChanged: (index) => setState(() => _currentIndex = index),
            itemBuilder: (context, index) {
              final imageWidget = Padding(
                padding: const EdgeInsets.all(20),
                child: AppNetworkImage(
                  imageUrl: images[index],
                  fit: BoxFit.contain,
                ),
              );

              // Animate the first image with Hero to match ProductCard.
              if (index == 0) {
                return Hero(
                  tag: 'product-image-${widget.productId}',
                  child: imageWidget,
                );
              }
              return imageWidget;
            },
          ),
          // Show numeric counter & indicator dots only when there are 2+ images.
          if (images.length > 1) ...[
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_currentIndex + 1} / ${images.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 12,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  images.length,
                  (index) {
                    final isActive = index == _currentIndex;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: isActive ? 18 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: isActive
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outline.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ],
      ),
    ),
    );
  }
}
