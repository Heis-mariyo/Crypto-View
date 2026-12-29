import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../effects/loading_skeleton.dart';
import '../models/crypto_models.dart';
import '../providers/favorites_provider.dart';
import '../providers/market_provider.dart';
import '../services/crypto_api_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/coin_avatar.dart';
import '../widgets/price_change_badge.dart';
import '../widgets/responsive_layout.dart';

class CoinDetailScreen extends StatefulWidget {
  final dynamic coin;

  const CoinDetailScreen({super.key, required this.coin});

  @override
  State<CoinDetailScreen> createState() => _CoinDetailScreenState();
}

class _CoinDetailScreenState extends State<CoinDetailScreen> {
  late final CryptoCoin _coin;
  late final CryptoApiService _api;

  TimeRange _selectedRange = TimeRange.w1;
  List<ChartPoint> _points = const [];
  bool _isLoadingChart = true;
  String? _chartError;
  ChartPoint? _scrubbedPoint;

  @override
  void initState() {
    super.initState();
    _coin = CryptoCoin.fromDynamic(widget.coin);
    _api = context.read<MarketProvider?>()?.apiService ?? CryptoApiService();
    _loadChart(_selectedRange);
  }

  Future<void> _loadChart(TimeRange range, {bool forceRefresh = false}) async {
    setState(() {
      _selectedRange = range;
      _isLoadingChart = true;
      _chartError = null;
      _scrubbedPoint = null;
    });

    try {
      final data = await _api.fetchCoinChart(
        _coin.id,
        range,
        forceRefresh: forceRefresh,
      );
      if (!mounted) return;
      setState(() {
        _points = data;
        _isLoadingChart = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _chartError = e.toString();
        _isLoadingChart = false;
      });
    }
  }

  double get _rangePercentChange {
    if (_points.length < 2 || _points.first.price == 0) {
      return _coin.percentChange24h;
    }
    final first = _points.first.price;
    final last = _scrubbedPoint?.price ?? _points.last.price;
    return ((last - first) / first) * 100.0;
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveBreakpoints.isDesktop(context);
    final activePrice = _scrubbedPoint?.price ?? _coin.price;
    final activeChange =
        _points.length >= 2 ? _rangePercentChange : _coin.percentChange24h;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: ResponsiveContainer(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: _DetailTopBar(coin: _coin),
              ),
            ),
            SliverToBoxAdapter(
              child: ResponsiveContainer(
                padding: EdgeInsets.fromLTRB(
                  isDesktop ? 32 : 16,
                  8,
                  isDesktop ? 32 : 16,
                  32,
                ),
                child: isDesktop
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 7,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _PriceHero(
                                  coin: _coin,
                                  price: activePrice,
                                  percentChange: activeChange,
                                  rangeLabel: _selectedRange.label,
                                  scrubbedTimestamp: _scrubbedPoint?.timestamp,
                                ),
                                const SizedBox(height: 20),
                                _ChartCard(
                                  points: _points,
                                  selectedRange: _selectedRange,
                                  isLoading: _isLoadingChart,
                                  errorMessage: _chartError,
                                  onSelectRange: (r) => _loadChart(r),
                                  onRetry: () => _loadChart(
                                    _selectedRange,
                                    forceRefresh: true,
                                  ),
                                  onScrub: (pt) {
                                    setState(() => _scrubbedPoint = pt);
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            flex: 5,
                            child: _StatisticsSection(coin: _coin),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _PriceHero(
                            coin: _coin,
                            price: activePrice,
                            percentChange: activeChange,
                            rangeLabel: _selectedRange.label,
                            scrubbedTimestamp: _scrubbedPoint?.timestamp,
                          ),
                          const SizedBox(height: 20),
                          _ChartCard(
                            points: _points,
                            selectedRange: _selectedRange,
                            isLoading: _isLoadingChart,
                            errorMessage: _chartError,
                            onSelectRange: (r) => _loadChart(r),
                            onRetry: () => _loadChart(
                              _selectedRange,
                              forceRefresh: true,
                            ),
                            onScrub: (pt) {
                              setState(() => _scrubbedPoint = pt);
                            },
                          ),
                          const SizedBox(height: 24),
                          _StatisticsSection(coin: _coin),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailTopBar extends StatelessWidget {
  final CryptoCoin coin;

  const _DetailTopBar({required this.coin});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back',
          style: IconButton.styleFrom(
            backgroundColor: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppColors.border),
            ),
          ),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 18,
          ),
        ),
        const SizedBox(width: 12),
        CoinAvatar(symbol: coin.symbol, imageUrl: coin.image, size: 36),
        const SizedBox(width: 10),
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
                  if (coin.marketCapRank != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        '#${coin.marketCapRank}',
                        style: AppTypography.micro.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              Text(coin.symbol, style: AppTypography.caption),
            ],
          ),
        ),
        Consumer<FavoritesProvider>(
          builder: (context, favorites, _) {
            final isFav = favorites.isFavorite(coin);
            return IconButton(
              onPressed: () => favorites.toggleFavorite(coin),
              tooltip: isFav ? 'Remove from Watchlist' : 'Add to Watchlist',
              style: IconButton.styleFrom(
                backgroundColor:
                    isFav ? AppColors.accentSoft : AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isFav ? AppColors.borderAccent : AppColors.border,
                  ),
                ),
              ),
              icon: Icon(
                isFav ? Icons.star_rounded : Icons.star_outline_rounded,
                color: isFav ? AppColors.accent : AppColors.textSecondary,
                size: 21,
              ),
            );
          },
        ),
      ],
    );
  }
}

class _PriceHero extends StatelessWidget {
  final CryptoCoin coin;
  final double price;
  final double percentChange;
  final String rangeLabel;
  final DateTime? scrubbedTimestamp;

  const _PriceHero({
    required this.coin,
    required this.price,
    required this.percentChange,
    required this.rangeLabel,
    required this.scrubbedTimestamp,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          CryptoFormatters.formatPrice(price),
          style: AppTypography.displayPrice,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            PriceChangeBadge(percentChange: percentChange),
            const SizedBox(width: 10),
            Text(
              scrubbedTimestamp != null
                  ? CryptoFormatters.formatFullTimestamp(scrubbedTimestamp!)
                  : '$rangeLabel performance',
              style: AppTypography.caption,
            ),
          ],
        ),
      ],
    );
  }
}

class _ChartCard extends StatelessWidget {
  final List<ChartPoint> points;
  final TimeRange selectedRange;
  final bool isLoading;
  final String? errorMessage;
  final ValueChanged<TimeRange> onSelectRange;
  final VoidCallback onRetry;
  final ValueChanged<ChartPoint?> onScrub;

  const _ChartCard({
    required this.points,
    required this.selectedRange,
    required this.isLoading,
    required this.errorMessage,
    required this.onSelectRange,
    required this.onRetry,
    required this.onScrub,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TimeRangeSelector(
            selected: selectedRange,
            onSelect: onSelectRange,
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 240,
            child: _buildChartContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildChartContent() {
    if (isLoading) {
      return const ChartSkeleton();
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.show_chart_rounded,
                color: AppColors.textMuted,
                size: 28,
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: AppTypography.caption,
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: onRetry,
                style: TextButton.styleFrom(foregroundColor: AppColors.accent),
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Retry Chart'),
              ),
            ],
          ),
        ),
      );
    }

    if (points.length < 2) {
      return const Center(
        child: Text(
          'No historical price points available for this range.',
          style: AppTypography.caption,
        ),
      );
    }

    var minY = points.first.price;
    var maxY = points.first.price;
    for (final pt in points) {
      if (pt.price < minY) minY = pt.price;
      if (pt.price > maxY) maxY = pt.price;
    }
    final range = maxY - minY;
    final yPadding = range == 0 ? (minY == 0 ? 1.0 : minY * 0.02) : range * 0.1;

    final isPositive = points.last.price >= points.first.price;
    final lineColor = isPositive ? AppColors.accent : AppColors.negative;
    final showDate =
        selectedRange != TimeRange.h1 && selectedRange != TimeRange.h24;

    final spots = <FlSpot>[
      for (var i = 0; i < points.length; i++)
        FlSpot(i.toDouble(), points[i].price),
    ];

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (points.length - 1).toDouble(),
        minY: minY - yPadding,
        maxY: maxY + yPadding,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: (maxY - minY) == 0 ? 1 : (maxY - minY) / 3,
          getDrawingHorizontalLine: (_) => const FlLine(
            color: AppColors.divider,
            strokeWidth: 1,
            dashArray: [4, 4],
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 56,
              maxIncluded: false,
              minIncluded: false,
              getTitlesWidget: (value, meta) {
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Text(
                    CryptoFormatters.formatPrice(value),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.micro.copyWith(
                      fontFeatures: AppTypography.tabular,
                    ),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              interval: (points.length / 4).clamp(1, points.length.toDouble()),
              getTitlesWidget: (value, meta) {
                final idx = value.round();
                if (idx < 0 || idx >= points.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    CryptoFormatters.formatChartAxisTime(
                      points[idx].timestamp,
                      showDate: showDate,
                    ),
                    style: AppTypography.micro,
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          handleBuiltInTouches: true,
          touchCallback: (event, response) {
            if (!event.isInterestedForInteractions ||
                response == null ||
                response.lineBarSpots == null ||
                response.lineBarSpots!.isEmpty) {
              if (event is FlTapUpEvent ||
                  event is FlPanEndEvent ||
                  event is FlLongPressEnd) {
                onScrub(null);
              }
              return;
            }
            final idx = response.lineBarSpots!.first.x.round().clamp(
                  0,
                  points.length - 1,
                );
            onScrub(points[idx]);
          },
          getTouchedSpotIndicator: (barData, spotIndexes) {
            return spotIndexes.map((_) {
              return TouchedSpotIndicatorData(
                FlLine(
                  color: AppColors.accent.withValues(alpha: 0.5),
                  strokeWidth: 1.2,
                  dashArray: [3, 3],
                ),
                FlDotData(
                  show: true,
                  getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                    radius: 4.5,
                    color: AppColors.accent,
                    strokeWidth: 2,
                    strokeColor: AppColors.textPrimary,
                  ),
                ),
              );
            }).toList();
          },
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => AppColors.surfaceElevated,
            tooltipBorder: const BorderSide(color: AppColors.borderStrong),
            tooltipBorderRadius: BorderRadius.circular(10),
            fitInsideHorizontally: true,
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final idx = spot.x.round().clamp(0, points.length - 1);
                final pt = points[idx];
                return LineTooltipItem(
                  '${CryptoFormatters.formatPrice(pt.price)}\n',
                  AppTypography.priceMedium.copyWith(fontSize: 13),
                  children: [
                    TextSpan(
                      text: CryptoFormatters.formatFullTimestamp(pt.timestamp),
                      style: AppTypography.micro.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                );
              }).toList();
            },
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.22,
            color: lineColor,
            barWidth: 2.4,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  lineColor.withValues(alpha: 0.22),
                  lineColor.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ],
      ),
      duration: const Duration(milliseconds: 260),
    );
  }
}

class _TimeRangeSelector extends StatelessWidget {
  final TimeRange selected;
  final ValueChanged<TimeRange> onSelect;

  const _TimeRangeSelector({
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          for (final range in TimeRange.values)
            Expanded(
              child: GestureDetector(
                onTap: () => onSelect(range),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: range == selected
                        ? AppColors.accent
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    range.label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: range == selected
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatisticsSection extends StatelessWidget {
  final CryptoCoin coin;

  const _StatisticsSection({required this.coin});

  @override
  Widget build(BuildContext context) {
    final stats = [
      (
        'Market Cap',
        CryptoFormatters.formatCompactUsd(coin.marketCap),
      ),
      (
        '24h Volume',
        CryptoFormatters.formatCompactUsd(coin.volume24h),
      ),
      (
        '24h High',
        coin.high24h != null
            ? CryptoFormatters.formatPrice(coin.high24h!)
            : '--',
      ),
      (
        '24h Low',
        coin.low24h != null
            ? CryptoFormatters.formatPrice(coin.low24h!)
            : '--',
      ),
      (
        'Circulating Supply',
        CryptoFormatters.formatCompactNumber(
          coin.circulatingSupply,
          suffix: coin.symbol,
        ),
      ),
      (
        'All-Time High',
        coin.ath != null ? CryptoFormatters.formatPrice(coin.ath!) : '--',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Key Statistics', style: AppTypography.sectionTitle),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: stats.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 86,
          ),
          itemBuilder: (_, index) {
            final item = stats[index];
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    item.$1,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption,
                  ),
                  Text(
                    item.$2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.priceLarge.copyWith(fontSize: 16),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
