import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/rating_badge.dart';
import '../../domain/entities/product.dart';

/// Displays essential product details: category, brand, stock, title,
/// price, discount, rating, description, and key product info.
class ProductInfoSection extends StatelessWidget {
  const ProductInfoSection({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final originalPrice = product.originalPrice;
    final hasDiscount = product.discountPercentage >= 1 && originalPrice != null;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _InfoPill(
                label: product.formattedCategory,
                backgroundColor: theme.colorScheme.primaryContainer,
                textColor: theme.colorScheme.onPrimaryContainer,
              ),
              if (product.brand != null && product.brand!.isNotEmpty)
                _InfoPill(
                  label: product.brand!,
                  backgroundColor: AppTheme.neutralPillBackground,
                  textColor: AppTheme.neutralPillText,
                ),
              _StockPill(
                stock: product.stock,
                availabilityStatus: product.availabilityStatus,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            product.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '\$${product.price.toStringAsFixed(2)}',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    if (hasDiscount) ...[
                      Text(
                        '\$${originalPrice.toStringAsFixed(2)}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.outline,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.discountBadgeColor
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${product.discountPercentage.toStringAsFixed(1)}% ${AppStrings.off}',
                          style: const TextStyle(
                            color: AppTheme.discountBadgeColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              RatingBadge(rating: product.rating),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            AppStrings.description,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            product.description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          _AdditionalInfoCard(product: product),
        ],
      ),
    );
  }
}

/// Small rounded pill badge used for category and brand labels.
class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Color-coded stock availability pill (green, amber for low stock, red for 0).
class _StockPill extends StatelessWidget {
  const _StockPill({
    required this.stock,
    this.availabilityStatus,
  });

  final int stock;
  final String? availabilityStatus;

  @override
  Widget build(BuildContext context) {
    final bool isOutOfStock = stock <= 0;
    final bool isLowStock = stock > 0 && stock <= 10;

    final Color color = isOutOfStock
        ? AppTheme.discountBadgeColor
        : (isLowStock ? AppTheme.lowStockColor : AppTheme.inStockColor);

    final String label = availabilityStatus?.isNotEmpty == true
        ? '$availabilityStatus ($stock)'
        : (isOutOfStock
            ? AppStrings.outOfStock
            : '${AppStrings.inStock} ($stock)');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Card listing optional warranty, shipping, and return policy rows.
class _AdditionalInfoCard extends StatelessWidget {
  const _AdditionalInfoCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = <(IconData, String, String)>[
      if (product.warrantyInformation != null &&
          product.warrantyInformation!.isNotEmpty)
        (
          Icons.verified_user_outlined,
          AppStrings.warranty,
          product.warrantyInformation!,
        ),
      if (product.shippingInformation != null &&
          product.shippingInformation!.isNotEmpty)
        (
          Icons.local_shipping_outlined,
          AppStrings.shipping,
          product.shippingInformation!,
        ),
      if (product.returnPolicy != null && product.returnPolicy!.isNotEmpty)
        (
          Icons.assignment_return_outlined,
          AppStrings.returnPolicy,
          product.returnPolicy!,
        ),
    ];

    if (rows.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.productDetailsSectionTitle,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            for (int i = 0; i < rows.length; i++) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      rows[i].$1,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 96,
                      child: Text(
                        rows[i].$2,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        rows[i].$3,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (i < rows.length - 1)
                const Divider(height: 1, color: AppTheme.cardBorderColor),
            ],
          ],
        ),
      ),
    );
  }
}
