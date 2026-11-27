import '../../domain/repositories/market_stats_repository.dart';
import '../datasources/market_stats_remote_datasource.dart';
import '../models/market_stats_model.dart';

class MarketStatsRepositoryImpl implements MarketStatsRepository {
  MarketStatsRepositoryImpl({required this.remoteDataSource});

  final MarketStatsRemoteDataSource remoteDataSource;

  @override
  Future<MarketStats> getMarketStats() {
    return remoteDataSource.getMarketStats();
  }
}
