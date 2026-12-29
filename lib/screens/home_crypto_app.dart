import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../effects/loading_skeleton.dart';
import '../models/crypto_models.dart';
import '../providers/favorites_provider.dart';
import '../providers/market_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/coin_list_row.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/state_views.dart';
import 'coin_detail_screen.dart';

enum _MarketFilter { all, gainers, losers }

class HomeCryptoApp extends StatefulWidget {
  const HomeCryptoApp({super.key});

  @override
  State<HomeCryptoApp> createState() => _HomeCryptoAppState();
}

class _HomeCryptoAppState extends State<HomeCryptoApp> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  MarketSortField _sortField = MarketSortField.rank;
  bool _sortAscending = true;
  _MarketFilter _filter = _MarketFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final market = context.read<MarketProvider>();
    final favorites = context.read<FavoritesProvider>();
    await market.loadMarketData(forceRefresh: true);
    if (mounted && market.coins.isNotEmpty) {
      favorites.syncWithMarkets(market.coins);
    }
  }

  List<CryptoCoin> _applyQueryAndSort(List<CryptoCoin> input) {
    Iterable<CryptoCoin> result = input;

    if (_searchQuery.isNotEmpty) {
      result = result.where(
        (c) =>
            c.symbol.toLowerCase().contains(_searchQuery) ||
            c.name.toLowerCase().contains(_searchQuery),
      );
    }

    switch (_filter) {
      case _MarketFilter.all:
        break;
      case _MarketFilter.gainers:
        result = result.where((c) => c.percentChange24h >= 0);
      case _MarketFilter.losers:
        result = result.where((c) => c.percentChange24h < 0);
    }

    final list = result.toList();
    list.sort((a, b) {
      int cmp;
      switch (_sortField) {
        case MarketSortField.rank:
          cmp = (a.marketCapRank ?? 9999).compareTo(b.marketCapRank ?? 9999);
        case MarketSortField.price:
          cmp = a.price.compareTo(b.price);
        case MarketSortField.change24h:
          cmp = a.percentChange24h.compareTo(b.percentChange24h);
        case MarketSortField.marketCap:
          cmp = a.marketCap.compareTo(b.marketCap);
      }
      return _sortAscending ? cmp : -cmp;
    });

    return list;
  }

  void _onSortSelected(MarketSortField field) {
    setState(() {
      if (_sortField == field) {
        _sortAscending = !_sortAscending;
      } else {
        _sortField = field;
        _sortAscending = field == MarketSortField.rank;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Consumer<MarketProvider>(
          builder: (context, market, _) {
            final filteredCoins = _applyQueryAndSort(market.coins);

            return Column(
              children: [
                _MarketsHeader(
                  totalAssets: market.coins.length,
                  isLoading: market.isLoading,
                  onRefresh: _refresh,
                ),
                ResponsiveContainer(
                  child: Column(
                    children: [
                      _SearchField(
                        controller: _searchController,
                        query: _searchQuery,
                        onChanged: (val) {
                          setState(
                            () => _searchQuery = val.trim().toLowerCase(),
                          );
                        },
                        onClear: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      ),
                      const SizedBox(height: 12),
                      _FilterAndSortBar(
                        filter: _filter,
                        sortField: _sortField,
                        sortAscending: _sortAscending,
                        onFilterChanged: (f) => setState(() => _filter = f),
                        onSortChanged: _onSortSelected,
                      ),
                      const SizedBox(height: 8),
                      if (ResponsiveBreakpoints.of(context) !=
                          ScreenSize.mobile)
                        const _DesktopTableHeader(),
                    ],
                  ),
                ),
                Expanded(child: _buildBody(market, filteredCoins)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(MarketProvider market, List<CryptoCoin> filteredCoins) {
    if (market.isLoading && market.coins.isEmpty) {
      return const ResponsiveContainer(child: MarketListSkeleton());
    }

    if (market.errorMessage != null && market.coins.isEmpty) {
      return ErrorStateView(message: market.errorMessage!, onRetry: _refresh);
    }

    if (filteredCoins.isEmpty) {
      return EmptyStateView(
        icon: Icons.search_off_rounded,
        title: 'No Matching Assets',
        subtitle: 'Try another symbol, name, or reset your active filters.',
        actionLabel: 'Reset Filters',
        onAction: () {
          _searchController.clear();
          setState(() {
            _searchQuery = '';
            _filter = _MarketFilter.all;
            _sortField = MarketSortField.rank;
            _sortAscending = true;
          });
        },
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      color: AppColors.accent,
      backgroundColor: AppColors.surfaceElevated,
      child: ResponsiveContainer(
        child: ListView.separated(
          padding: const EdgeInsets.only(top: 4, bottom: 112),
          itemCount: filteredCoins.length,
          separatorBuilder: (_, _) => const Divider(
            height: 1,
            indent: 12,
            endIndent: 12,
            color: AppColors.divider,
          ),
          itemBuilder: (context, index) {
            final coin = filteredCoins[index];
            return CoinListRow(
              coin: coin,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CoinDetailScreen(coin: coin),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _MarketsHeader extends StatelessWidget {
  final int totalAssets;
  final bool isLoading;
  final VoidCallback onRefresh;

  const _MarketsHeader({
    required this.totalAssets,
    required this.isLoading,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveContainer(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Row(
        children: [
          const Text('Markets', style: AppTypography.headline),
          if (totalAssets > 0) ...[
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                '$totalAssets assets',
                style: AppTypography.micro.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
          const Spacer(),
          IconButton(
            onPressed: isLoading ? null : onRefresh,
            tooltip: 'Refresh prices',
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

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchField({
    required this.controller,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: AppTypography.body,
      cursorColor: AppColors.accent,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.surface,
        hintText: 'Search by coin name or ticker...',
        hintStyle: AppTypography.body.copyWith(color: AppColors.textMuted),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.textSecondary,
          size: 20,
        ),
        suffixIcon: query.isEmpty
            ? null
            : IconButton(
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppColors.textSecondary,
                  size: 18,
                ),
                onPressed: onClear,
              ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.4),
        ),
      ),
    );
  }
}

class _FilterAndSortBar extends StatelessWidget {
  final _MarketFilter filter;
  final MarketSortField sortField;
  final bool sortAscending;
  final ValueChanged<_MarketFilter> onFilterChanged;
  final ValueChanged<MarketSortField> onSortChanged;

  const _FilterAndSortBar({
    required this.filter,
    required this.sortField,
    required this.sortAscending,
    required this.onFilterChanged,
    required this.onSortChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _FilterPill(
            label: 'All',
            selected: filter == _MarketFilter.all,
            onTap: () => onFilterChanged(_MarketFilter.all),
          ),
          const SizedBox(width: 8),
          _FilterPill(
            label: 'Gainers',
            selected: filter == _MarketFilter.gainers,
            onTap: () => onFilterChanged(_MarketFilter.gainers),
          ),
          const SizedBox(width: 8),
          _FilterPill(
            label: 'Losers',
            selected: filter == _MarketFilter.losers,
            onTap: () => onFilterChanged(_MarketFilter.losers),
          ),
          const SizedBox(width: 14),
          Container(
            width: 1,
            margin: const EdgeInsets.symmetric(vertical: 6),
            color: AppColors.divider,
          ),
          const SizedBox(width: 14),
          for (final field in MarketSortField.values) ...[
            _SortPill(
              label: field.label,
              selected: sortField == field,
              ascending: sortAscending,
              onTap: () => onSortChanged(field),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.accentSoft : AppColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.borderAccent : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.accent : AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _SortPill extends StatelessWidget {
  final String label;
  final bool selected;
  final bool ascending;
  final VoidCallback onTap;

  const _SortPill({
    required this.label,
    required this.selected,
    required this.ascending,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.surfaceElevated : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.borderStrong : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: selected
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (selected) ...[
              const SizedBox(width: 4),
              Icon(
                ascending
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
                size: 13,
                color: AppColors.accent,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DesktopTableHeader extends StatelessWidget {
  const _DesktopTableHeader();

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveBreakpoints.isDesktop(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 52, 6),
      child: Row(
        children: [
          const SizedBox(
            width: 32,
            child: Text('#', style: AppTypography.micro),
          ),
          const Expanded(
            flex: 3,
            child: Text('ASSET', style: AppTypography.micro),
          ),
          const SizedBox(
            width: 84,
            child: Text(
              '7D TREND',
              textAlign: TextAlign.center,
              style: AppTypography.micro,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            flex: 2,
            child: Text(
              'MARKET CAP',
              textAlign: TextAlign.right,
              style: AppTypography.micro,
            ),
          ),
          if (isDesktop) ...[
            const SizedBox(width: 16),
            const Expanded(
              flex: 2,
              child: Text(
                '24H VOLUME',
                textAlign: TextAlign.right,
                style: AppTypography.micro,
              ),
            ),
          ],
          const SizedBox(width: 14),
          const Expanded(
            flex: 2,
            child: Text(
              'PRICE / 24H',
              textAlign: TextAlign.right,
              style: AppTypography.micro,
            ),
          ),
        ],
      ),
    );
  }
}
