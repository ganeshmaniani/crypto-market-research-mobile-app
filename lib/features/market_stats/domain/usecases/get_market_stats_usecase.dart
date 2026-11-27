import '../../data/models/market_stats_model.dart';
import '../repositories/market_stats_repository.dart';

class GetMarketStatsUseCase {
  GetMarketStatsUseCase(this.repository);

  final MarketStatsRepository repository;

  Future<MarketStats> call() {
    return repository.getMarketStats();
  }
}
