import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/market_stats_remote_datasource.dart';
import '../../data/repositories/market_stats_repository_impl.dart';
import '../../domain/repositories/market_stats_repository.dart';
import '../../domain/usecases/get_market_stats_usecase.dart';

final marketStatsRemoteDataSourceProvider =
    Provider<MarketStatsRemoteDataSource>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return MarketStatsRemoteDataSourceImpl(apiService: apiService);
});

final marketStatsRepositoryProvider = Provider<MarketStatsRepository>((ref) {
  return MarketStatsRepositoryImpl(
    remoteDataSource: ref.watch(marketStatsRemoteDataSourceProvider),
  );
});

final getMarketStatsUseCaseProvider = Provider<GetMarketStatsUseCase>((ref) {
  return GetMarketStatsUseCase(ref.watch(marketStatsRepositoryProvider));
});
