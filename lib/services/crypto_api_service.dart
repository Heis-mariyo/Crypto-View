import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/crypto_models.dart';

class CryptoApiException implements Exception {
  final String message;
  final int? statusCode;

  const CryptoApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class _CacheEntry<T> {
  final T data;
  final DateTime fetchedAt;

  _CacheEntry(this.data) : fetchedAt = DateTime.now();

  bool isFresh(Duration ttl) => DateTime.now().difference(fetchedAt) < ttl;
}

/// CoinGecko API service with in-memory TTL caching.
class CryptoApiService {
  CryptoApiService({http.Client? client}) : _client = client ?? http.Client();

  static const String _baseUrl = 'https://api.coingecko.com/api/v3';
  final http.Client _client;

  _CacheEntry<List<CryptoCoin>>? _marketsCache;
  _CacheEntry<GlobalMarketData>? _globalCache;
  _CacheEntry<List<String>>? _trendingCache;
  final Map<String, _CacheEntry<List<ChartPoint>>> _chartCache = {};

  Future<List<CryptoCoin>> fetchMarkets({
    int perPage = 50,
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh &&
        _marketsCache != null &&
        _marketsCache!.isFresh(const Duration(seconds: 60))) {
      return _marketsCache!.data;
    }

    final uri = Uri.parse(
      '$_baseUrl/coins/markets?vs_currency=usd&order=market_cap_desc'
      '&per_page=$perPage&page=1&sparkline=true&price_change_percentage=24h',
    );

    final response = await _getWithHandling(uri);
    final List<dynamic> decoded = json.decode(response.body) as List<dynamic>;
    final coins = decoded
        .whereType<Map<String, dynamic>>()
        .map(CryptoCoin.fromMarketJson)
        .toList(growable: false);

    _marketsCache = _CacheEntry(coins);
    return coins;
  }

  Future<GlobalMarketData> fetchGlobalMarketData({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh &&
        _globalCache != null &&
        _globalCache!.isFresh(const Duration(minutes: 2))) {
      return _globalCache!.data;
    }

    final uri = Uri.parse('$_baseUrl/global');
    final response = await _getWithHandling(uri);
    final decoded = json.decode(response.body) as Map<String, dynamic>;
    final globalData = GlobalMarketData.fromJson(decoded);
    _globalCache = _CacheEntry(globalData);
    return globalData;
  }

  Future<List<String>> fetchTrendingCoinIds({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh &&
        _trendingCache != null &&
        _trendingCache!.isFresh(const Duration(minutes: 3))) {
      return _trendingCache!.data;
    }

    final uri = Uri.parse('$_baseUrl/search/trending');
    final response = await _getWithHandling(uri);
    final decoded = json.decode(response.body) as Map<String, dynamic>;
    final coins = (decoded['coins'] as List<dynamic>?) ?? [];
    final ids = coins
        .whereType<Map<String, dynamic>>()
        .map((entry) => entry['item'] as Map<String, dynamic>?)
        .whereType<Map<String, dynamic>>()
        .map((item) => (item['id'] ?? '').toString())
        .where((id) => id.isNotEmpty)
        .toList(growable: false);

    _trendingCache = _CacheEntry(ids);
    return ids;
  }

  Future<List<ChartPoint>> fetchCoinChart(
    String coinId,
    TimeRange range, {
    bool forceRefresh = false,
  }) async {
    if (coinId.isEmpty) {
      throw const CryptoApiException('Asset identifier unavailable for chart.');
    }

    final cacheKey = '${coinId}_${range.name}';
    final cached = _chartCache[cacheKey];
    if (!forceRefresh &&
        cached != null &&
        cached.isFresh(const Duration(minutes: 2))) {
      return cached.data;
    }

    final uri = Uri.parse(
      '$_baseUrl/coins/$coinId/market_chart?vs_currency=usd&days=${range.apiDays}',
    );
    final response = await _getWithHandling(uri);
    final decoded = json.decode(response.body) as Map<String, dynamic>;
    final rawPrices = (decoded['prices'] as List<dynamic>?) ?? [];

    var points = rawPrices
        .whereType<List<dynamic>>()
        .where((pair) => pair.length >= 2)
        .map((pair) {
          final ms = (pair[0] as num).toInt();
          final price = (pair[1] as num).toDouble();
          return ChartPoint(
            timestamp: DateTime.fromMillisecondsSinceEpoch(ms),
            price: price,
          );
        })
        .toList();

    // For 1H, slice the last ~60 minutes from the 1-day granularity response.
    if (range == TimeRange.h1 && points.isNotEmpty) {
      final cutoff =
          points.last.timestamp.subtract(const Duration(hours: 1));
      final sliced =
          points.where((p) => !p.timestamp.isBefore(cutoff)).toList();
      if (sliced.length >= 2) {
        points = sliced;
      }
    }

    _chartCache[cacheKey] = _CacheEntry(points);
    return points;
  }

  Future<http.Response> _getWithHandling(Uri uri) async {
    try {
      final response =
          await _client.get(uri).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        return response;
      }
      if (response.statusCode == 429) {
        throw const CryptoApiException(
          'Rate limit reached on CoinGecko. Please wait a moment and retry.',
          statusCode: 429,
        );
      }
      throw CryptoApiException(
        'Market data request failed (HTTP ${response.statusCode}).',
        statusCode: response.statusCode,
      );
    } on CryptoApiException {
      rethrow;
    } catch (e) {
      debugPrint('CryptoApiService error: $e');
      throw const CryptoApiException(
        'Unable to reach market data service. Check your internet connection and try again.',
      );
    }
  }
}
