import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/crypto_models.dart';
import '../providers/favorites_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'coin_avatar.dart';
import 'price_change_badge.dart';
import 'responsive_layout.dart';
import 'sparkline_chart.dart';

/// Scannable cryptocurrency row with rank, icon, sparkline, price, 24h change, and watchlist toggle.
/// Adapts to show Market Cap & 24h Volume columns on tablet and desktop.
class CoinListRow extends StatelessWidget {
  final CryptoCoin coin;
  final VoidCallback onTap;
  final bool showRank;
  final bool showExtendedColumns;

  const CoinListRow({
    super.key,
    required this.coin,
    required this.onTap,
    this.showRank = true,
    this.showExtendedColumns = true,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = ResponsiveBreakpoints.of(context);
    final isWide = showExtendedColumns && screenSize != ScreenSize.mobile;
    final isDesktop = showExtendedColumns && screenSize == ScreenSize.desktop;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        hoverColor: AppColors.surface.withValues(alpha: 0.7),
        splashColor: AppColors.accentSoft,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              if (showRank) ...[
                SizedBox(
                  width: 26,
                  child: Text(
                    coin.marketCapRank != null ? '${coin.marketCapRank}' : '-',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textMuted,
                      fontFeatures: AppTypography.tabular,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              CoinAvatar(
                symbol: coin.symbol,
                imageUrl: coin.image,
                size: 38,
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            coin.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.cardTitle,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      coin.symbol,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: isWide ? 84 : 62,
                height: 28,
                child: SparklineChart(
                  prices: coin.sparkline7d,
                  isPositive: coin.isPositive,
                ),
              ),
              if (isWide) ...[
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: Text(
                    CryptoFormatters.formatCompactUsd(coin.marketCap),
                    textAlign: TextAlign.right,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                      fontFeatures: AppTypography.tabular,
                    ),
                  ),
                ),
              ],
              if (isDesktop) ...[
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: Text(
                    CryptoFormatters.formatCompactUsd(coin.volume24h),
                    textAlign: TextAlign.right,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                      fontFeatures: AppTypography.tabular,
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 14),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      CryptoFormatters.formatPrice(coin.price),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.priceMedium,
                    ),
                    const SizedBox(height: 4),
                    PriceChangeBadge(
                      percentChange: coin.percentChange24h,
                      compact: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Consumer<FavoritesProvider>(
                builder: (context, favorites, _) {
                  final isFav = favorites.isFavorite(coin);
                  return IconButton(
                    onPressed: () => favorites.toggleFavorite(coin),
                    tooltip: isFav ? 'Remove from Watchlist' : 'Add to Watchlist',
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      isFav ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: isFav ? AppColors.accent : AppColors.textMuted,
                      size: 20,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
