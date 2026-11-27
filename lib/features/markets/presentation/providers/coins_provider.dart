import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../data/models/coin_model.dart';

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

class CoinSearchSortState {
  const CoinSearchSortState({
    this.query = '',
    this.filterBy = CoinFilterOption.all,
    this.sortBy = CoinSortOption.marketCap,
    this.ascending = false,
  });

  final String query;
  final CoinFilterOption filterBy;
  final CoinSortOption sortBy;
  final bool ascending;

  CoinSearchSortState copyWith({
    String? query,
    CoinFilterOption? filterBy,
    CoinSortOption? sortBy,
    bool? ascending,
  }) {
    return CoinSearchSortState(
      query: query ?? this.query,
      filterBy: filterBy ?? this.filterBy,
      sortBy: sortBy ?? this.sortBy,
      ascending: ascending ?? this.ascending,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CoinSearchSortState &&
            other.query == query &&
            other.filterBy == filterBy &&
            other.sortBy == sortBy &&
            other.ascending == ascending;
  }

  @override
  int get hashCode => Object.hash(query, filterBy, sortBy, ascending);
}

class CoinsNotifier extends AsyncNotifier<List<Coin>> {
  @override
  Future<List<Coin>> build() {
    return ref.watch(getCoinsUseCaseProvider)();
  }

  Future<void> refresh() async {
    if (state.hasError || !state.hasValue) {
      state = const AsyncLoading();
    }

    final nextState = await AsyncValue.guard(
      () => ref.read(getCoinsUseCaseProvider)(),
    );
    if (!ref.mounted) return;
    state = nextState;
  }
}

final coinsProvider = AsyncNotifierProvider<CoinsNotifier, List<Coin>>(
  CoinsNotifier.new,
  retry: noAutoRetry,
);

class CoinSearchSortNotifier extends Notifier<CoinSearchSortState> {
  @override
  CoinSearchSortState build() => const CoinSearchSortState();

  void setQuery(String query) {
    state = state.copyWith(query: query);
  }

  void clearQuery() {
    state = state.copyWith(query: '');
  }

  void setFilterOption(CoinFilterOption filterBy) {
    state = state.copyWith(filterBy: filterBy);
  }

  void setSortOption(CoinSortOption sortBy) {
    state = state.copyWith(sortBy: sortBy);
  }

  void toggleSortDirection() {
    state = state.copyWith(ascending: !state.ascending);
  }

  void reset() {
    state = const CoinSearchSortState();
  }
}

final coinSearchSortProvider =
    NotifierProvider<CoinSearchSortNotifier, CoinSearchSortState>(
  CoinSearchSortNotifier.new,
);

final filteredCoinsProvider = Provider<AsyncValue<List<Coin>>>((ref) {
  final coinsAsync = ref.watch(coinsProvider);
  final searchSort = ref.watch(coinSearchSortProvider);

  return coinsAsync.whenData(
    (coins) => _applySearchAndSort(coins, searchSort),
  );
});

List<Coin> _applySearchAndSort(
  List<Coin> coins,
  CoinSearchSortState searchSort,
) {
  final normalizedQuery = searchSort.query.trim().toLowerCase();

  final filtered = coins.where((coin) {
    final matchesQuery = normalizedQuery.isEmpty ||
        coin.name.toLowerCase().contains(normalizedQuery) ||
        coin.symbol.toLowerCase().contains(normalizedQuery);

    if (!matchesQuery) return false;

    final change = coin.priceChangePercentage24h;
    switch (searchSort.filterBy) {
      case CoinFilterOption.all:
        return true;
      case CoinFilterOption.gainers:
        return change != null && change > 0;
      case CoinFilterOption.losers:
        return change != null && change < 0;
    }
  }).toList();

  filtered.sort((a, b) => _compareCoins(a, b, searchSort));
  return filtered;
}

int _compareCoins(Coin a, Coin b, CoinSearchSortState searchSort) {
  final double? valueA;
  final double? valueB;

  switch (searchSort.sortBy) {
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

  return searchSort.ascending
      ? valueA.compareTo(valueB)
      : valueB.compareTo(valueA);
}
