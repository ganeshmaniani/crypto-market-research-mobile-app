import '../../../../core/utils/json_helpers.dart';

class CoinDetail {
  const CoinDetail({
    required this.id,
    required this.symbol,
    required this.name,
    this.image,
    this.description,
    this.marketCapRank,
    this.currentPrice,
    this.priceChangePercentage24h,
    this.priceChangePercentage7d,
    this.priceChangePercentage30d,
    this.marketCap,
    this.totalVolume,
    this.high24h,
    this.low24h,
    this.circulatingSupply,
    this.totalSupply,
    this.maxSupply,
    this.ath,
    this.atl,
  });

  final String id;
  final String symbol;
  final String name;
  final String? image;
  final String? description;
  final int? marketCapRank;
  final double? currentPrice;
  final double? priceChangePercentage24h;
  final double? priceChangePercentage7d;
  final double? priceChangePercentage30d;
  final double? marketCap;
  final double? totalVolume;
  final double? high24h;
  final double? low24h;
  final double? circulatingSupply;
  final double? totalSupply;
  final double? maxSupply;
  final double? ath;
  final double? atl;

  factory CoinDetail.fromJson(Map<String, dynamic> json) {
    final imageValue = parseString(json['image']);
    final descriptionValue = parseString(json['description']);

    return CoinDetail(
      id: parseString(json['id']),
      symbol: parseString(json['symbol']).toUpperCase(),
      name: parseString(json['name']),
      image: imageValue.isEmpty ? null : imageValue,
      description: descriptionValue.isEmpty ? null : descriptionValue,
      marketCapRank: parseInt(json['market_cap_rank']),
      currentPrice: parseDouble(json['current_price']),
      priceChangePercentage24h: parseDouble(
        json['price_change_percentage_24h'],
      ),
      priceChangePercentage7d: parseDouble(json['price_change_percentage_7d']),
      priceChangePercentage30d: parseDouble(
        json['price_change_percentage_30d'],
      ),
      marketCap: parseDouble(json['market_cap']),
      totalVolume: parseDouble(json['total_volume']),
      high24h: parseDouble(json['high_24h']),
      low24h: parseDouble(json['low_24h']),
      circulatingSupply: parseDouble(json['circulating_supply']),
      totalSupply: parseDouble(json['total_supply']),
      maxSupply: parseDouble(json['max_supply']),
      ath: parseDouble(json['ath']),
      atl: parseDouble(json['atl']),
    );
  }
}
