import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../effects/loading_skeleton.dart';
import '../models/crypto_models.dart';
import '../providers/favorites_provider.dart';
import '../providers/market_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/coin_avatar.dart';
import '../widgets/coin_list_row.dart';
import '../widgets/price_change_badge.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/sparkline_chart.dart';
import '../widgets/state_views.dart';
import 'coin_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback onOpenMarkets;

  const DashboardScreen({
    super.key,
    required this.onOpenMarkets,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  MarketCategory _selectedCategory = MarketCategory.popular;

  Future<void> _refresh() async {
    final market = context.read<MarketProvider>();
    final favorites = context.read<FavoritesProvider>();
    await market.loadMarketData(forceRefresh: true);
    if (mounted && market.coins.isNotEmpty) {
      favorites.syncWithMarkets(market.coins);
    }
  }

  void _openCoinDetail(CryptoCoin coin) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CoinDetailScreen(coin: coin)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Consumer<MarketProvider>(
          builder: (context, market, _) {
            if (market.isLoading && market.coins.isEmpty) {
              return Column(
                children: [
                  _DashboardHeader(
                    isLoading: true,
                    onRefresh: _refresh,
                    onOpenMarkets: widget.onOpenMarkets,
                  ),
                  const Expanded(child: DashboardSkeleton()),
                ],
              );
            }

            if (market.errorMessage != null && market.coins.isEmpty) {
              return Column(
                children: [
                  _DashboardHeader(
                    isLoading: false,
                    onRefresh: _refresh,
                    onOpenMarkets: widget.onOpenMarkets,
                  ),
                  Expanded(
                    child: ErrorStateView(
                      message: market.errorMessage!,
                      onRetry: _refresh,
                    ),
                  ),
                ],
              );
            }

            final featured = market.featuredCoin;
            final trending = market.trendingCoins;
            final categoryCoins = market.coinsForCategory(_selectedCategory);
            final isDesktop = ResponsiveBreakpoints.isDesktop(context);

            return RefreshIndicator(
              onRefresh: _refresh,
              color: AppColors.accent,
              backgroundColor: AppColors.surfaceElevated,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: _DashboardHeader(
                      isLoading: market.isLoading,
                      onRefresh: _refresh,
                      onOpenMarkets: widget.onOpenMarkets,
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: ResponsiveContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          if (isDesktop && featured != null)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 5,
                                  child: _MarketOverviewBand(
                                    globalData: market.globalData,
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  flex: 7,
                                  child: _FeaturedAssetCard(
                                    coin: featured,
                                    onTap: () => _openCoinDetail(featured),
                                  ),
                                ),
                              ],
                            )
                          else ...[
                            _MarketOverviewBand(globalData: market.globalData),
                            if (featured != null) ...[
                              const SizedBox(height: 20),
                              _FeaturedAssetCard(
                                coin: featured,
                                onTap: () => _openCoinDetail(featured),
                              ),
                            ],
                          ],
                          const SizedBox(height: 28),
                          _SectionHeader(
                            title: 'Trending Assets',
                            actionLabel: 'See all',
                            onAction: widget.onOpenMarkets,
                          ),
                          const SizedBox(height: 12),
                          _TrendingSection(
                            coins: trending,
                            onSelect: _openCoinDetail,
                          ),
                          const SizedBox(height: 28),
                          _SectionHeader(
                            title: 'Market Movers',
                            actionLabel: 'Full list',
                            onAction: widget.onOpenMarkets,
                          ),
                          const SizedBox(height: 12),
                          _CategorySelector(
                            selected: _selectedCategory,
                            onSelected: (cat) {
                              setState(() => _selectedCategory = cat);
                            },
                          ),
                          const SizedBox(height: 12),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            child: _CategoryList(
                              key: ValueKey(_selectedCategory),
                              coins: categoryCoins,
                              onSelect: _openCoinDetail,
                            ),
                          ),
                          const SizedBox(height: 112),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onRefresh;
  final VoidCallback onOpenMarkets;

  const _DashboardHeader({
    required this.isLoading,
    required this.onRefresh,
    required this.onOpenMarkets,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveContainer(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.accentSoft,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.borderAccent),
            ),
            child: const Icon(
              Icons.insights_rounded,
              color: AppColors.accent,
              size: 19,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Crypto View', style: AppTypography.headline),
                Text(
                  'Live Market Intelligence',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: isLoading ? null : onRefresh,
            tooltip: 'Refresh market data',
            style: IconButton.styleFrom(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: AppColors.border),
              ),
            ),
            icon: isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.accent,
                    ),
                  )
                : const Icon(
                    Icons.refresh_rounded,
                    color: AppColors.textPrimary,
                    size: 20,
                  ),
          ),
        ],
      ),
    );
  }
}

class _MarketOverviewBand extends StatelessWidget {
  final GlobalMarketData? globalData;

  const _MarketOverviewBand({required this.globalData});

  @override
  Widget build(BuildContext context) {
    final cap = globalData != null
        ? CryptoFormatters.formatCompactUsd(globalData!.totalMarketCapUsd)
        : '--';
    final vol = globalData != null
        ? CryptoFormatters.formatCompactUsd(globalData!.totalVolume24hUsd)
        : '--';
    final btcDom = globalData != null
        ? '${globalData!.btcDominance.toStringAsFixed(1)}%'
        : '--';
    final ethDom = globalData != null
        ? '${globalData!.ethDominance.toStringAsFixed(1)}%'
        : '--';
    final change24h = globalData?.marketCapChangePercentage24h;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Global Market', style: AppTypography.caption),
              const Spacer(),
              if (change24h != null)
                PriceChangeBadge(percentChange: change24h, compact: true),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            cap,
            style: AppTypography.displayPrice.copyWith(fontSize: 28),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _OverviewMetric(label: '24h Volume', value: vol),
              ),
              Container(width: 1, height: 30, color: AppColors.divider),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 14),
                  child: _OverviewMetric(label: 'BTC Dom', value: btcDom),
                ),
              ),
              Container(width: 1, height: 30, color: AppColors.divider),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 14),
                  child: _OverviewMetric(label: 'ETH Dom', value: ethDom),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OverviewMetric extends StatelessWidget {
  final String label;
  final String value;

  const _OverviewMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.micro),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.priceMedium.copyWith(fontSize: 14),
        ),
      ],
    );
  }
}

class _FeaturedAssetCard extends StatelessWidget {
  final CryptoCoin coin;
  final VoidCallback onTap;

  const _FeaturedAssetCard({
    required this.coin,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.borderAccent),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CoinAvatar(
                    symbol: coin.symbol,
                    imageUrl: coin.image,
                    size: 42,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                coin.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.sectionTitle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.accentSoft,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'FEATURED',
                                style: TextStyle(
                                  color: AppColors.accent,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${coin.symbol} • Rank #${coin.marketCapRank ?? 1}',
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 15,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          CryptoFormatters.formatPrice(coin.price),
                          style: AppTypography.displayPrice.copyWith(
                            fontSize: 28,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            PriceChangeBadge(
                              percentChange: coin.percentChange24h,
                            ),
                            const SizedBox(width: 8),
                            const Text('24h', style: AppTypography.caption),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 120,
                    height: 54,
                    child: SparklineChart(
                      prices: coin.sparkline7d,
                      isPositive: coin.isPositive,
                      strokeWidth: 2.2,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrendingSection extends StatelessWidget {
  final List<CryptoCoin> coins;
  final ValueChanged<CryptoCoin> onSelect;

  const _TrendingSection({
    required this.coins,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    if (coins.isEmpty) {
      return const SizedBox.shrink();
    }

    final screenSize = ResponsiveBreakpoints.of(context);
    if (screenSize == ScreenSize.desktop) {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: coins.length.clamp(0, 4),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          mainAxisExtent: 146,
        ),
        itemBuilder: (_, index) => _TrendingCard(
          coin: coins[index],
          onTap: () => onSelect(coins[index]),
        ),
      );
    }

    return SizedBox(
      height: 146,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: coins.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, index) => SizedBox(
          width: 164,
          child: _TrendingCard(
            coin: coins[index],
            onTap: () => onSelect(coins[index]),
          ),
        ),
      ),
    );
  }
}

class _TrendingCard extends StatelessWidget {
  final CryptoCoin coin;
  final VoidCallback onTap;

  const _TrendingCard({required this.coin, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CoinAvatar(
                    symbol: coin.symbol,
                    imageUrl: coin.image,
                    size: 32,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          coin.symbol,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.cardTitle.copyWith(fontSize: 13.5),
                        ),
                        Text(
                          coin.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.micro,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Spacer(),
              SizedBox(
                height: 28,
                child: SparklineChart(
                  prices: coin.sparkline7d,
                  isPositive: coin.isPositive,
                ),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      CryptoFormatters.formatPrice(coin.price),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.priceMedium.copyWith(fontSize: 13.5),
                    ),
                  ),
                  const SizedBox(width: 6),
                  PriceChangeBadge(
                    percentChange: coin.percentChange24h,
                    compact: true,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title, style: AppTypography.sectionTitle),
        const Spacer(),
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.accent,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                actionLabel,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.arrow_forward_rounded, size: 15),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategorySelector extends StatelessWidget {
  final MarketCategory selected;
  final ValueChanged<MarketCategory> onSelected;

  const _CategorySelector({
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final cat in MarketCategory.values) ...[
            ChoiceChip(
              label: Text(cat.label),
              selected: cat == selected,
              onSelected: (_) => onSelected(cat),
              showCheckmark: false,
              backgroundColor: AppColors.surfaceSubtle,
              selectedColor: AppColors.accentSoft,
              side: BorderSide(
                color: cat == selected
                    ? AppColors.borderAccent
                    : AppColors.border,
              ),
              labelStyle: TextStyle(
                color: cat == selected
                    ? AppColors.accent
                    : AppColors.textSecondary,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _CategoryList extends StatelessWidget {
  final List<CryptoCoin> coins;
  final ValueChanged<CryptoCoin> onSelect;

  const _CategoryList({
    super.key,
    required this.coins,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < coins.length; i++) ...[
            CoinListRow(
              coin: coins[i],
              onTap: () => onSelect(coins[i]),
              showExtendedColumns: false,
            ),
            if (i < coins.length - 1)
              const Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: AppColors.divider,
              ),
          ],
        ],
      ),
    );
  }
}
