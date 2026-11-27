import '../../data/models/market_stats_model.dart';

abstract class MarketStatsRepository {
  Future<MarketStats> getMarketStats();
}
