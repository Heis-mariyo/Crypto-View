import 'package:crypto_app/main.dart';
import 'package:crypto_app/models/crypto_models.dart';
import 'package:crypto_app/providers/favorites_provider.dart';
import 'package:crypto_app/providers/market_provider.dart';
import 'package:crypto_app/screens/coin_detail_screen.dart';
import 'package:crypto_app/screens/main_screen.dart';
import 'package:crypto_app/theme/app_theme.dart';
import 'package:crypto_app/utils/formatters.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('CryptoApp renders Midnight Blue shell and sliding floating nav', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CryptoApp());

    expect(find.byType(MainScreen), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Markets'), findsOneWidget);
    expect(find.text('Watchlist'), findsOneWidget);

    // Only the active tab (Overview) has opacity 1.0 for its icon initially.
    await tester.tap(find.text('Markets'));
    await tester.pumpAndSettle();
    expect(find.text('Markets'), findsOneWidget);

    await tester.tap(find.text('Watchlist'));
    await tester.pumpAndSettle();
    expect(find.text('Your Watchlist Is Empty'), findsOneWidget);
  });

  test('FavoritesProvider toggles and syncs coins by id/symbol', () {
    final provider = FavoritesProvider();
    const btc = CryptoCoin(
      id: 'bitcoin',
      symbol: 'BTC',
      name: 'Bitcoin',
      image: '',
      price: 95000,
      percentChange24h: 2.5,
      marketCap: 1900000000000,
      volume24h: 35000000000,
    );

    expect(provider.isFavorite(btc), isFalse);
    provider.toggleFavorite(btc);
    expect(provider.isFavorite(btc), isTrue);
    expect(provider.favoriteCoins.length, 1);

    const updatedBtc = CryptoCoin(
      id: 'bitcoin',
      symbol: 'BTC',
      name: 'Bitcoin',
      image: '',
      price: 96500,
      percentChange24h: 3.1,
      marketCap: 1920000000000,
      volume24h: 36000000000,
    );
    provider.syncWithMarkets([updatedBtc]);
    expect(provider.favoriteCoins.first.price, 96500);

    provider.toggleFavorite(btc);
    expect(provider.isFavorite(btc), isFalse);
  });

  test('CryptoFormatters formats prices and compact USD accurately', () {
    expect(CryptoFormatters.formatPrice(95432.5), '\$95,432.50');
    expect(CryptoFormatters.formatPrice(0.004512), '\$0.004512');
    expect(CryptoFormatters.formatCompactUsd(1500000000000), '\$1.50T');
    expect(CryptoFormatters.formatPercent(2.456), '+2.46%');
    expect(CryptoFormatters.formatPercent(-1.2), '-1.20%');
  });

  testWidgets('CoinDetailScreen displays asset price, time ranges, and stats', (
    WidgetTester tester,
  ) async {
    const eth = CryptoCoin(
      id: 'ethereum',
      symbol: 'ETH',
      name: 'Ethereum',
      image: '',
      price: 3420.15,
      percentChange24h: 1.85,
      marketCap: 410000000000,
      volume24h: 18500000000,
      high24h: 3490.00,
      low24h: 3350.00,
      marketCapRank: 2,
      circulatingSupply: 120000000,
      ath: 4878.00,
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => FavoritesProvider()),
          ChangeNotifierProvider(create: (_) => MarketProvider()),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const CoinDetailScreen(coin: eth),
        ),
      ),
    );

    expect(find.text('Ethereum'), findsOneWidget);
    expect(find.text('ETH'), findsOneWidget);
    expect(find.text('\$3,420.15'), findsOneWidget);
    expect(find.text('1H'), findsOneWidget);
    expect(find.text('24H'), findsOneWidget);
    expect(find.text('1W'), findsOneWidget);
    expect(find.text('1M'), findsOneWidget);
    expect(find.text('1Y'), findsOneWidget);
    expect(find.text('ALL'), findsOneWidget);
    expect(find.text('Key Statistics'), findsOneWidget);
  });
}
