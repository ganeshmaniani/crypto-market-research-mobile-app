import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../data/models/coin_detail_model.dart';

class CoinDetailNotifier extends AsyncNotifier<CoinDetail> {
  CoinDetailNotifier(this.coinId);

  final String coinId;

  @override
  Future<CoinDetail> build() {
    return ref.watch(getCoinDetailUseCaseProvider)(coinId);
  }

  Future<void> refresh() async {
    if (state.hasError || !state.hasValue) {
      state = const AsyncLoading();
    }

    final nextState = await AsyncValue.guard(
      () => ref.read(getCoinDetailUseCaseProvider)(coinId),
    );
    if (!ref.mounted) return;
    state = nextState;
  }
}

final coinDetailProvider =
    AsyncNotifierProvider.family<CoinDetailNotifier, CoinDetail, String>(
  CoinDetailNotifier.new,
  retry: noAutoRetry,
);
