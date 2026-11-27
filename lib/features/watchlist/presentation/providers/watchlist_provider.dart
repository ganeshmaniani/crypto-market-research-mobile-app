import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../markets/data/models/coin_model.dart';
import '../../../markets/presentation/providers/coins_provider.dart';

class WatchlistNotifier extends AsyncNotifier<List<String>> {
  @override
  Future<List<String>> build() {
    return ref.watch(getWatchlistUseCaseProvider)();
  }

  Future<void> addCoin(String coinId) async {
    final normalizedId = coinId.trim();
    if (normalizedId.isEmpty) return;

    final current = state.value ?? await future;
    if (!ref.mounted || current.contains(normalizedId)) return;

    final updated = [...current, normalizedId];
    await ref.read(saveWatchlistUseCaseProvider)(updated);
    if (!ref.mounted) return;

    state = AsyncData(updated);
  }

  Future<void> removeCoin(String coinId) async {
    final normalizedId = coinId.trim();
    if (normalizedId.isEmpty) return;

    final current = state.value ?? await future;
    if (!ref.mounted || !current.contains(normalizedId)) return;

    final updated = current.where((id) => id != normalizedId).toList();
    await ref.read(saveWatchlistUseCaseProvider)(updated);
    if (!ref.mounted) return;

    state = AsyncData(updated);
  }

  Future<void> toggleCoin(String coinId) async {
    final normalizedId = coinId.trim();
    if (normalizedId.isEmpty) return;

    final current = state.value ?? await future;
    if (!ref.mounted) return;

    if (current.contains(normalizedId)) {
      await removeCoin(normalizedId);
    } else {
      await addCoin(normalizedId);
    }
  }
}

final watchlistProvider =
    AsyncNotifierProvider<WatchlistNotifier, List<String>>(
  WatchlistNotifier.new,
);

final isCoinWatchlistedProvider = Provider.family<bool, String>((ref, coinId) {
  final ids = ref.watch(watchlistProvider).value ?? const <String>[];
  return ids.contains(coinId);
});

final watchlistCoinsProvider = Provider<AsyncValue<List<Coin>>>((ref) {
  final coinsAsync = ref.watch(coinsProvider);
  final watchlistAsync = ref.watch(watchlistProvider);

  if (watchlistAsync.isLoading && !watchlistAsync.hasValue) {
    return const AsyncLoading();
  }
  if (watchlistAsync.hasError && !watchlistAsync.hasValue) {
    return AsyncError(watchlistAsync.error!, watchlistAsync.stackTrace!);
  }

  final savedIds = (watchlistAsync.value ?? const <String>[]).toSet();
  return coinsAsync.whenData(
    (coins) => coins.where((coin) => savedIds.contains(coin.id)).toList(),
  );
});
