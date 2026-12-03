import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/theme/app_theme.dart';

/// Responsive grid configuration shared by the product list and loading shimmer.
SliverGridDelegateWithFixedCrossAxisCount productGridDelegate(double width) {
  final int crossAxisCount;
  final double childAspectRatio;

  if (width >= 900) {
    crossAxisCount = 4;
    childAspectRatio = 0.72;
  } else if (width >= 600) {
    crossAxisCount = 3;
    childAspectRatio = 0.70;
  } else if (width < 360) {
    crossAxisCount = 2;
    childAspectRatio = 0.62;
  } else {
    crossAxisCount = 2;
    childAspectRatio = 0.68;
  }

  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: crossAxisCount,
    mainAxisSpacing: 12,
    crossAxisSpacing: 12,
    childAspectRatio: childAspectRatio,
  );
}

/// Animated shimmer skeleton grid shown while products are loading.
class ProductGridShimmer extends StatelessWidget {
  const ProductGridShimmer({super.key, this.itemCount = 6});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Shimmer.fromColors(
          baseColor: AppTheme.shimmerBaseColor,
          highlightColor: AppTheme.shimmerHighlightColor,
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: productGridDelegate(constraints.maxWidth),
            itemCount: itemCount,
            itemBuilder: (context, index) {
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
