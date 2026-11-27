import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../data/models/market_stats_model.dart';

class MarketStatsNotifier extends AsyncNotifier<MarketStats> {
  @override
  Future<MarketStats> build() {
    return ref.watch(getMarketStatsUseCaseProvider)();
  }

  Future<void> refresh() async {
    if (state.hasError || !state.hasValue) {
      state = const AsyncLoading();
    }

    final nextState = await AsyncValue.guard(
      () => ref.read(getMarketStatsUseCaseProvider)(),
    );
    if (!ref.mounted) return;
    state = nextState;
  }
}

final marketStatsProvider =
    AsyncNotifierProvider<MarketStatsNotifier, MarketStats>(
  MarketStatsNotifier.new,
  retry: noAutoRetry,
);
