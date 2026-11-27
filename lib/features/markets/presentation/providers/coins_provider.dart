import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/markets_remote_datasource.dart';
import '../../data/models/coin_model.dart';
import '../../data/repositories/markets_repository_impl.dart';
import '../../domain/repositories/markets_repository.dart';
import '../../domain/usecases/get_coins_usecase.dart';

final marketsRemoteDataSourceProvider =
    Provider<MarketsRemoteDataSource>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return MarketsRemoteDataSourceImpl(apiService: apiService);
});

final marketsRepositoryProvider = Provider<MarketsRepository>((ref) {
  return MarketsRepositoryImpl(
    remoteDataSource: ref.watch(marketsRemoteDataSourceProvider),
  );
});

final getCoinsUseCaseProvider = Provider<GetCoinsUseCase>((ref) {
  return GetCoinsUseCase(ref.watch(marketsRepositoryProvider));
});

enum CoinSortOption {
  marketCap,
  price,
  change24h,
}

enum CoinFilterOption {
  all,
  gainers,
  losers,
}

List<Coin> filterAndSortCoins(
  List<Coin> coins, {
  required String query,
  required CoinFilterOption filterBy,
  required CoinSortOption sortBy,
  required bool ascending,
}) {
  final normalizedQuery = query.trim().toLowerCase();

  final filtered = coins.where((coin) {
    final matchesQuery = normalizedQuery.isEmpty ||
        coin.name.toLowerCase().contains(normalizedQuery) ||
        coin.symbol.toLowerCase().contains(normalizedQuery);

    if (!matchesQuery) return false;

    final change = coin.priceChangePercentage24h;
    switch (filterBy) {
      case CoinFilterOption.all:
        return true;
      case CoinFilterOption.gainers:
        return change != null && change > 0;
      case CoinFilterOption.losers:
        return change != null && change < 0;
    }
  }).toList();

  filtered.sort((a, b) => _compareCoins(a, b, sortBy: sortBy, ascending: ascending));
  return filtered;
}

int _compareCoins(
  Coin a,
  Coin b, {
  required CoinSortOption sortBy,
  required bool ascending,
}) {
  final double? valueA;
  final double? valueB;

  switch (sortBy) {
    case CoinSortOption.marketCap:
      valueA = a.marketCap;
      valueB = b.marketCap;
    case CoinSortOption.price:
      valueA = a.currentPrice;
      valueB = b.currentPrice;
    case CoinSortOption.change24h:
      valueA = a.priceChangePercentage24h;
      valueB = b.priceChangePercentage24h;
  }

  if (valueA == null && valueB == null) return 0;
  if (valueA == null) return 1;
  if (valueB == null) return -1;

  return ascending ? valueA.compareTo(valueB) : valueB.compareTo(valueA);
}
