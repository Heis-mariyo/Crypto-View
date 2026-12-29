import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Semantic positive/negative percentage badge.
class PriceChangeBadge extends StatelessWidget {
  final double percentChange;
  final bool compact;

  const PriceChangeBadge({
    super.key,
    required this.percentChange,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = percentChange >= 0;
    final color = isPositive ? AppColors.positive : AppColors.negative;
    final bgColor = isPositive
        ? AppColors.positiveSoft
        : AppColors.negativeSoft;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPositive
                ? Icons.arrow_drop_up_rounded
                : Icons.arrow_drop_down_rounded,
            color: color,
            size: compact ? 15 : 17,
          ),
          Text(
            CryptoFormatters.formatPercent(percentChange),
            style: TextStyle(
              color: color,
              fontSize: compact ? 11.5 : 12.5,
              fontWeight: FontWeight.w600,
              fontFeatures: AppTypography.tabular,
            ),
          ),
        ],
      ),
    );
  }
}
