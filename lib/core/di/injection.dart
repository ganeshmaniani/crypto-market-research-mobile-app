import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/coin_details/data/datasources/coin_details_remote_datasource.dart';
import '../../features/coin_details/data/repositories/coin_details_repository_impl.dart';
import '../../features/coin_details/domain/repositories/coin_details_repository.dart';
import '../../features/coin_details/domain/usecases/get_coin_chart_usecase.dart';
import '../../features/coin_details/domain/usecases/get_coin_detail_usecase.dart';
import '../../features/market_stats/data/datasources/market_stats_remote_datasource.dart';
import '../../features/market_stats/data/repositories/market_stats_repository_impl.dart';
import '../../features/market_stats/domain/repositories/market_stats_repository.dart';
import '../../features/market_stats/domain/usecases/get_market_stats_usecase.dart';
import '../../features/markets/data/datasources/markets_remote_datasource.dart';
import '../../features/markets/data/repositories/markets_repository_impl.dart';
import '../../features/markets/domain/repositories/markets_repository.dart';
import '../../features/markets/domain/usecases/get_coins_usecase.dart';
import '../../features/watchlist/data/datasources/watchlist_local_datasource.dart';
import '../../features/watchlist/data/repositories/watchlist_repository_impl.dart';
import '../../features/watchlist/domain/repositories/watchlist_repository.dart';
import '../../features/watchlist/domain/usecases/get_watchlist_usecase.dart';
import '../../features/watchlist/domain/usecases/save_watchlist_usecase.dart';
import '../api/api_service.dart';
import '../api/dio_client.dart';
import '../storage/shared_pref_service.dart';

Duration? noAutoRetry(int retryCount, Object error) => null;

// Core services
final sharedPrefServiceProvider = Provider<SharedPrefService>((ref) {
  return SharedPrefService();
});

final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient();
});

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiServiceImpl(dioClient: ref.watch(dioClientProvider));
});

// Markets module
final marketsRemoteDataSourceProvider = Provider<MarketsRemoteDataSource>((ref) {
  return MarketsRemoteDataSourceImpl(apiService: ref.watch(apiServiceProvider));
});

final marketsRepositoryProvider = Provider<MarketsRepository>((ref) {
  return MarketsRepositoryImpl(
    remoteDataSource: ref.watch(marketsRemoteDataSourceProvider),
  );
});

final getCoinsUseCaseProvider = Provider<GetCoinsUseCase>((ref) {
  return GetCoinsUseCase(ref.watch(marketsRepositoryProvider));
});

// Coin details module
final coinDetailsRemoteDataSourceProvider =
    Provider<CoinDetailsRemoteDataSource>((ref) {
  return CoinDetailsRemoteDataSourceImpl(
    apiService: ref.watch(apiServiceProvider),
  );
});

final coinDetailsRepositoryProvider = Provider<CoinDetailsRepository>((ref) {
  return CoinDetailsRepositoryImpl(
    remoteDataSource: ref.watch(coinDetailsRemoteDataSourceProvider),
  );
});

final getCoinDetailUseCaseProvider = Provider<GetCoinDetailUseCase>((ref) {
  return GetCoinDetailUseCase(ref.watch(coinDetailsRepositoryProvider));
});

final getCoinChartUseCaseProvider = Provider<GetCoinChartUseCase>((ref) {
  return GetCoinChartUseCase(ref.watch(coinDetailsRepositoryProvider));
});

// Market stats module
final marketStatsRemoteDataSourceProvider =
    Provider<MarketStatsRemoteDataSource>((ref) {
  return MarketStatsRemoteDataSourceImpl(
    apiService: ref.watch(apiServiceProvider),
  );
});

final marketStatsRepositoryProvider = Provider<MarketStatsRepository>((ref) {
  return MarketStatsRepositoryImpl(
    remoteDataSource: ref.watch(marketStatsRemoteDataSourceProvider),
  );
});

final getMarketStatsUseCaseProvider = Provider<GetMarketStatsUseCase>((ref) {
  return GetMarketStatsUseCase(ref.watch(marketStatsRepositoryProvider));
});

// Watchlist module
final watchlistLocalDataSourceProvider = Provider<WatchlistLocalDataSource>((ref) {
  return WatchlistLocalDataSourceImpl(
    sharedPrefService: ref.watch(sharedPrefServiceProvider),
  );
});

final watchlistRepositoryProvider = Provider<WatchlistRepository>((ref) {
  return WatchlistRepositoryImpl(
    localDataSource: ref.watch(watchlistLocalDataSourceProvider),
  );
});

final getWatchlistUseCaseProvider = Provider<GetWatchlistUseCase>((ref) {
  return GetWatchlistUseCase(ref.watch(watchlistRepositoryProvider));
});

final saveWatchlistUseCaseProvider = Provider<SaveWatchlistUseCase>((ref) {
  return SaveWatchlistUseCase(ref.watch(watchlistRepositoryProvider));
});
