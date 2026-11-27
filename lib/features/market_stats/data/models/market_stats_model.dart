import '../../../../core/utils/json_helpers.dart';

class MarketStats {
  const MarketStats({
    this.activeCryptocurrencies,
    this.markets,
    this.totalMarketCapUsd,
    this.totalVolume24hUsd,
    this.marketCapChangePercentage24hUsd,
    this.btcDominance,
    this.ethDominance,
    this.updatedAt,
  });

  final int? activeCryptocurrencies;
  final int? markets;
  final double? totalMarketCapUsd;
  final double? totalVolume24hUsd;
  final double? marketCapChangePercentage24hUsd;
  final double? btcDominance;
  final double? ethDominance;
  final DateTime? updatedAt;

  factory MarketStats.fromJson(Map<String, dynamic> json) {
    final updatedAtSeconds = parseInt(json['updated_at']);

    return MarketStats(
      activeCryptocurrencies: parseInt(json['active_cryptocurrencies']),
      markets: parseInt(json['markets']),
      totalMarketCapUsd: parseDouble(json['total_market_cap_usd']),
      totalVolume24hUsd: parseDouble(json['total_volume_24h_usd']),
      marketCapChangePercentage24hUsd: parseDouble(
        json['market_cap_change_percentage_24h_usd'],
      ),
      btcDominance: parseDouble(json['btc_dominance']),
      ethDominance: parseDouble(json['eth_dominance']),
      updatedAt: updatedAtSeconds != null
          ? DateTime.fromMillisecondsSinceEpoch(updatedAtSeconds * 1000)
          : null,
    );
  }
}
