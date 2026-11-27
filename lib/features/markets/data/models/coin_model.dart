import '../../../../core/utils/json_helpers.dart';

class Coin {
  const Coin({
    required this.id,
    required this.symbol,
    required this.name,
    this.image,
    this.currentPrice,
    this.marketCap,
    this.marketCapRank,
    this.totalVolume,
    this.high24h,
    this.low24h,
    this.priceChangePercentage24h,
    this.circulatingSupply,
    this.totalSupply,
    this.maxSupply,
  });

  final String id;
  final String symbol;
  final String name;
  final String? image;
  final double? currentPrice;
  final double? marketCap;
  final int? marketCapRank;
  final double? totalVolume;
  final double? high24h;
  final double? low24h;
  final double? priceChangePercentage24h;
  final double? circulatingSupply;
  final double? totalSupply;
  final double? maxSupply;

  factory Coin.fromJson(Map<String, dynamic> json) {
    final imageValue = parseString(json['image']);

    return Coin(
      id: parseString(json['id']),
      symbol: parseString(json['symbol']).toUpperCase(),
      name: parseString(json['name']),
      image: imageValue.isEmpty ? null : imageValue,
      currentPrice: parseDouble(json['current_price']),
      marketCap: parseDouble(json['market_cap']),
      marketCapRank: parseInt(json['market_cap_rank']),
      totalVolume: parseDouble(json['total_volume']),
      high24h: parseDouble(json['high_24h']),
      low24h: parseDouble(json['low_24h']),
      priceChangePercentage24h: parseDouble(
        json['price_change_percentage_24h'],
      ),
      circulatingSupply: parseDouble(json['circulating_supply']),
      totalSupply: parseDouble(json['total_supply']),
      maxSupply: parseDouble(json['max_supply']),
    );
  }
}
