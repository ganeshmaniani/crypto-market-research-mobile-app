import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/coin_details_remote_datasource.dart';
import '../../data/repositories/coin_details_repository_impl.dart';
import '../../domain/repositories/coin_details_repository.dart';
import '../../domain/usecases/get_coin_detail_usecase.dart';

final coinDetailsRemoteDataSourceProvider =
    Provider<CoinDetailsRemoteDataSource>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return CoinDetailsRemoteDataSourceImpl(apiService: apiService);
});

final coinDetailsRepositoryProvider = Provider<CoinDetailsRepository>((ref) {
  return CoinDetailsRepositoryImpl(
    remoteDataSource: ref.watch(coinDetailsRemoteDataSourceProvider),
  );
});

final getCoinDetailUseCaseProvider = Provider<GetCoinDetailUseCase>((ref) {
  return GetCoinDetailUseCase(ref.watch(coinDetailsRepositoryProvider));
});
