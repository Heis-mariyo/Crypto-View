import 'package:material_ui/material_ui.dart';
import '../models/crypto_models.dart';
import '../services/crypto_api_service.dart';

/// Shared market state for Dashboard and Markets screens.
class MarketProvider extends ChangeNotifier {
  MarketProvider({CryptoApiService? apiService})
    : _api = apiService ?? CryptoApiService();

  final CryptoApiService _api;

  List<CryptoCoin> _coins = [];
  GlobalMarketData? _globalData;
  List<String> _trendingIds = [];
  bool _isLoading = false;
  String? _errorMessage;
  DateTime? _lastUpdated;

  List<CryptoCoin> get coins => _coins;
  GlobalMarketData? get globalData => _globalData;
  List<String> get trendingIds => _trendingIds;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  DateTime? get lastUpdated => _lastUpdated;
  CryptoApiService get apiService => _api;

  CryptoCoin? get featuredCoin {
    if (_coins.isEmpty) return null;
    return _coins.first;
  }

  List<CryptoCoin> get trendingCoins {
    if (_coins.isEmpty) return const [];
    if (_trendingIds.isNotEmpty) {
      final byId = {for (final c in _coins) c.id: c};
      final matched = _trendingIds
          .map((id) => byId[id])
          .whereType<CryptoCoin>()
          .toList();
      if (matched.isNotEmpty) return matched.take(8).toList();
    }
    final sorted = [..._coins]
      ..sort((a, b) => b.volume24h.compareTo(a.volume24h));
    return sorted.take(8).toList();
  }

  List<CryptoCoin> coinsForCategory(MarketCategory category) {
    if (_coins.isEmpty) return const [];
    switch (category) {
      case MarketCategory.popular:
        return _coins.take(6).toList();
      case MarketCategory.gainers:
        final sorted = [..._coins]
          ..sort((a, b) => b.percentChange24h.compareTo(a.percentChange24h));
        return sorted.take(6).toList();
      case MarketCategory.losers:
        final sorted = [..._coins]
          ..sort((a, b) => a.percentChange24h.compareTo(b.percentChange24h));
        return sorted.take(6).toList();
      case MarketCategory.trending:
        return trendingCoins.take(6).toList();
    }
  }

  Future<void> loadMarketData({bool forceRefresh = false}) async {
    if (_isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final marketsFuture = _api.fetchMarkets(forceRefresh: forceRefresh);
      final globalFuture = _api
          .fetchGlobalMarketData(forceRefresh: forceRefresh)
          .then<GlobalMarketData?>((v) => v)
          .catchError((_) => _globalData);
      final trendingFuture = _api
          .fetchTrendingCoinIds(forceRefresh: forceRefresh)
          .catchError((_) => _trendingIds);

      final results = await Future.wait<dynamic>([
        marketsFuture,
        globalFuture,
        trendingFuture,
      ]);

      _coins = results[0] as List<CryptoCoin>;
      _globalData = results[1] as GlobalMarketData?;
      _trendingIds = results[2] as List<String>;
      _lastUpdated = DateTime.now();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
