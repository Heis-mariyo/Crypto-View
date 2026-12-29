/// Supported time ranges for historical price charts.
enum TimeRange {
  h1('1H', '1'),
  h24('24H', '1'),
  w1('1W', '7'),
  m1('1M', '30'),
  y1('1Y', '365'),
  all('ALL', 'max');

  const TimeRange(this.label, this.apiDays);

  final String label;
  final String apiDays;
}

/// Sort options for the Markets list.
enum MarketSortField {
  rank('Rank'),
  price('Price'),
  change24h('24h %'),
  marketCap('Market Cap');

  const MarketSortField(this.label);

  final String label;
}

/// Dashboard market category tabs.
enum MarketCategory {
  popular('Popular'),
  gainers('Top Gainers'),
  losers('Top Losers'),
  trending('Trending');

  const MarketCategory(this.label);

  final String label;
}

/// A single historical price point.
class ChartPoint {
  final DateTime timestamp;
  final double price;

  const ChartPoint({
    required this.timestamp,
    required this.price,
  });
}

/// Global cryptocurrency market overview metrics.
class GlobalMarketData {
  final double totalMarketCapUsd;
  final double totalVolume24hUsd;
  final double btcDominance;
  final double ethDominance;
  final double marketCapChangePercentage24h;
  final int activeCryptocurrencies;

  const GlobalMarketData({
    required this.totalMarketCapUsd,
    required this.totalVolume24hUsd,
    required this.btcDominance,
    required this.ethDominance,
    required this.marketCapChangePercentage24h,
    required this.activeCryptocurrencies,
  });

  factory GlobalMarketData.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map<String, dynamic>?) ?? json;
    final totalMarketCapMap =
        (data['total_market_cap'] as Map<String, dynamic>?) ?? {};
    final totalVolumeMap =
        (data['total_volume'] as Map<String, dynamic>?) ?? {};
    final marketCapPctMap =
        (data['market_cap_percentage'] as Map<String, dynamic>?) ?? {};

    return GlobalMarketData(
      totalMarketCapUsd:
          (totalMarketCapMap['usd'] as num?)?.toDouble() ?? 0.0,
      totalVolume24hUsd: (totalVolumeMap['usd'] as num?)?.toDouble() ?? 0.0,
      btcDominance: (marketCapPctMap['btc'] as num?)?.toDouble() ?? 0.0,
      ethDominance: (marketCapPctMap['eth'] as num?)?.toDouble() ?? 0.0,
      marketCapChangePercentage24h:
          (data['market_cap_change_percentage_24h_usd'] as num?)?.toDouble() ??
              0.0,
      activeCryptocurrencies:
          (data['active_cryptocurrencies'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Typed representation of a cryptocurrency asset from CoinGecko.
class CryptoCoin {
  final String id;
  final String symbol;
  final String name;
  final String image;
  final double price;
  final double percentChange24h;
  final double marketCap;
  final double volume24h;
  final double? high24h;
  final double? low24h;
  final int? marketCapRank;
  final double? circulatingSupply;
  final double? ath;
  final List<double> sparkline7d;

  const CryptoCoin({
    required this.id,
    required this.symbol,
    required this.name,
    required this.image,
    required this.price,
    required this.percentChange24h,
    required this.marketCap,
    required this.volume24h,
    this.high24h,
    this.low24h,
    this.marketCapRank,
    this.circulatingSupply,
    this.ath,
    this.sparkline7d = const [],
  });

  bool get isPositive => percentChange24h >= 0;

  factory CryptoCoin.fromMarketJson(Map<String, dynamic> json) {
    final sparklineMap = json['sparkline_in_7d'] as Map<String, dynamic>?;
    final rawSparkline = (sparklineMap?['price'] as List<dynamic>?) ?? [];
    final sparkline = rawSparkline
        .whereType<num>()
        .map((e) => e.toDouble())
        .toList(growable: false);

    return CryptoCoin(
      id: (json['id'] ?? '').toString(),
      symbol: (json['symbol'] ?? '').toString().toUpperCase(),
      name: (json['name'] ?? 'Unknown').toString(),
      image: (json['image'] ?? '').toString(),
      price: (json['current_price'] as num?)?.toDouble() ?? 0.0,
      percentChange24h:
          (json['price_change_percentage_24h'] as num?)?.toDouble() ?? 0.0,
      marketCap: (json['market_cap'] as num?)?.toDouble() ?? 0.0,
      volume24h: (json['total_volume'] as num?)?.toDouble() ?? 0.0,
      high24h: (json['high_24h'] as num?)?.toDouble(),
      low24h: (json['low_24h'] as num?)?.toDouble(),
      marketCapRank: (json['market_cap_rank'] as num?)?.toInt(),
      circulatingSupply: (json['circulating_supply'] as num?)?.toDouble(),
      ath: (json['ath'] as num?)?.toDouble(),
      sparkline7d: sparkline,
    );
  }

  /// Supports legacy Map-shaped coin objects if passed directly.
  factory CryptoCoin.fromDynamic(dynamic raw) {
    if (raw is CryptoCoin) return raw;
    if (raw is Map<String, dynamic>) {
      if (raw.containsKey('quote')) {
        final quote = (raw['quote']?['USD'] as Map<String, dynamic>?) ?? {};
        return CryptoCoin(
          id: (raw['id'] ?? raw['symbol'] ?? '').toString().toLowerCase(),
          symbol: (raw['symbol'] ?? '').toString().toUpperCase(),
          name: (raw['name'] ?? 'Unknown').toString(),
          image: (raw['image'] ?? '').toString(),
          price: (quote['price'] as num?)?.toDouble() ?? 0.0,
          percentChange24h:
              (quote['percent_change_24h'] as num?)?.toDouble() ?? 0.0,
          marketCap: (quote['market_cap'] as num?)?.toDouble() ?? 0.0,
          volume24h: (quote['volume_24h'] as num?)?.toDouble() ?? 0.0,
          high24h: (quote['high_24h'] as num?)?.toDouble(),
          low24h: (quote['low_24h'] as num?)?.toDouble(),
        );
      }
      return CryptoCoin.fromMarketJson(raw);
    }
    throw ArgumentError('Unsupported coin object: $raw');
  }
}
