import 'package:crypto_app/providers/favorites_provider.dart';
import 'package:crypto_app/theme/app_theme.dart';
import 'package:crypto_app/widgets/coin_list_row.dart';
import 'package:crypto_app/widgets/responsive_layout.dart';
import 'package:crypto_app/widgets/state_views.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'coin_detail_screen.dart';

class FavoritesCryptoApp extends StatelessWidget {
  final VoidCallback? onExploreMarkets;

  const FavoritesCryptoApp({super.key, this.onExploreMarkets});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Consumer<FavoritesProvider>(
          builder: (context, favorites, _) {
            final favCoins = favorites.favoriteCoins;

            return Column(
              children: [
                ResponsiveContainer(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  child: Row(
                    children: [
                      const Text('Watchlist', style: AppTypography.headline),
                      if (favCoins.isNotEmpty) ...[
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accentSoft,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.borderAccent),
                          ),
                          child: Text(
                            '${favCoins.length} saved',
                            style: AppTypography.micro.copyWith(
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: favCoins.isEmpty
                      ? EmptyStateView(
                          icon: Icons.star_outline_rounded,
                          title: 'Your Watchlist Is Empty',
                          subtitle:
                              'Star any cryptocurrency from Overview or Markets to monitor its price and 7-day trend here.',
                          actionLabel: onExploreMarkets != null
                              ? 'Explore Markets'
                              : null,
                          onAction: onExploreMarkets,
                        )
                      : ResponsiveContainer(
                          child: ListView.separated(
                            padding: const EdgeInsets.only(top: 4, bottom: 112),
                            itemCount: favCoins.length,
                            separatorBuilder: (_, _) => const Divider(
                              height: 1,
                              indent: 12,
                              endIndent: 12,
                              color: AppColors.divider,
                            ),
                            itemBuilder: (context, index) {
                              final coin = favCoins[index];
                              return CoinListRow(
                                coin: coin,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          CoinDetailScreen(coin: coin),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
