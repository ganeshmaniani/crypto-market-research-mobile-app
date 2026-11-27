import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/watchlist_local_datasource.dart';
import '../../data/repositories/watchlist_repository_impl.dart';
import '../../domain/repositories/watchlist_repository.dart';
import '../../domain/usecases/get_watchlist_usecase.dart';
import '../../domain/usecases/save_watchlist_usecase.dart';

final watchlistLocalDataSourceProvider =
    Provider<WatchlistLocalDataSource>((ref) {
  final sharedPref = ref.watch(sharedPrefServiceProvider);
  return WatchlistLocalDataSourceImpl(sharedPrefService: sharedPref);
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

class WatchlistNotifier extends Notifier<List<String>> {
  bool _hasLoaded = false;

  @override
  List<String> build() => const [];

  Future<void> loadWatchlist({bool forceRefresh = false}) async {
    if (_hasLoaded && !forceRefresh) return;
    final ids = await ref.read(getWatchlistUseCaseProvider)();
    if (!ref.mounted) return;
    _hasLoaded = true;
    state = ids;
  }

  Future<void> addCoin(String coinId) async {
    final normalizedId = coinId.trim();
    if (normalizedId.isEmpty) return;

    await loadWatchlist();
    if (!ref.mounted || state.contains(normalizedId)) return;

    final updated = [...state, normalizedId];
    await ref.read(saveWatchlistUseCaseProvider)(updated);
    if (!ref.mounted) return;

    state = updated;
  }

  Future<void> removeCoin(String coinId) async {
    final normalizedId = coinId.trim();
    if (normalizedId.isEmpty) return;

    await loadWatchlist();
    if (!ref.mounted || !state.contains(normalizedId)) return;

    final updated = state.where((id) => id != normalizedId).toList();
    await ref.read(saveWatchlistUseCaseProvider)(updated);
    if (!ref.mounted) return;

    state = updated;
  }

  Future<void> toggleCoin(String coinId) async {
    final normalizedId = coinId.trim();
    if (normalizedId.isEmpty) return;

    await loadWatchlist();
    if (!ref.mounted) return;

    if (state.contains(normalizedId)) {
      await removeCoin(normalizedId);
    } else {
      await addCoin(normalizedId);
    }
  }
}

final watchlistProvider = NotifierProvider<WatchlistNotifier, List<String>>(
  WatchlistNotifier.new,
);

final isCoinWatchlistedProvider = Provider.family<bool, String>((ref, coinId) {
  final ids = ref.watch(watchlistProvider);
  return ids.contains(coinId);
});
