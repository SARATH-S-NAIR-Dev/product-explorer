import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Compact star + numeric rating pill whose color reflects the rating tier.
class RatingBadge extends StatelessWidget {
  const RatingBadge({
    super.key,
    required this.rating,
    this.reviewCount,
  });

  final double rating;
  final int? reviewCount;

  /// Picks green (>= 4.0), amber (>= 2.5), or red (< 2.5) based on the
  /// rounded 1-decimal rating shown on screen.
  (Color accent, Color text) _colorsForRating(double displayRating) {
    if (displayRating >= 4.0) {
      return (AppTheme.ratingHighColor, AppTheme.ratingHighTextColor);
    }
    if (displayRating >= 2.5) {
      return (AppTheme.ratingMediumColor, AppTheme.ratingMediumTextColor);
    }
    return (AppTheme.ratingLowColor, AppTheme.ratingLowTextColor);
  }

  @override
  Widget build(BuildContext context) {
    // Compare using the rounded display string so "4.0" always renders green.
    final displayText = rating.toStringAsFixed(1);
    final displayRating = double.parse(displayText);
    final (accentColor, textColor) = _colorsForRating(displayRating);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star_rounded,
            size: 16,
            color: accentColor,
          ),
          const SizedBox(width: 4),
          Text(
            displayText,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          if (reviewCount != null) ...[
            const SizedBox(width: 4),
            Text(
              '($reviewCount)',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
