import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../data/models/chart_point_model.dart';

enum ChartPeriod {
  oneDay(days: 1, label: '1D'),
  sevenDays(days: 7, label: '7D'),
  thirtyDays(days: 30, label: '30D');

  const ChartPeriod({
    required this.days,
    required this.label,
  });

  final int days;
  final String label;
}

typedef ChartRequest = ({String coinId, ChartPeriod period});

class ChartPeriodNotifier extends Notifier<ChartPeriod> {
  @override
  ChartPeriod build() => ChartPeriod.sevenDays;

  void selectPeriod(ChartPeriod period) {
    state = period;
  }
}

final selectedChartPeriodProvider =
    NotifierProvider<ChartPeriodNotifier, ChartPeriod>(
  ChartPeriodNotifier.new,
);

class CoinChartNotifier extends AsyncNotifier<List<ChartPoint>> {
  CoinChartNotifier(this.request);

  final ChartRequest request;

  @override
  Future<List<ChartPoint>> build() {
    return ref.watch(getCoinChartUseCaseProvider)(
      request.coinId,
      days: request.period.days,
    );
  }

  Future<void> refresh() async {
    if (state.hasError || !state.hasValue) {
      state = const AsyncLoading();
    }

    final nextState = await AsyncValue.guard(
      () => ref.read(getCoinChartUseCaseProvider)(
        request.coinId,
        days: request.period.days,
      ),
    );
    if (!ref.mounted) return;
    state = nextState;
  }
}

final coinChartProvider = AsyncNotifierProvider.family<CoinChartNotifier,
    List<ChartPoint>, ChartRequest>(
  CoinChartNotifier.new,
  retry: noAutoRetry,
);

final selectedCoinChartProvider =
    Provider.family<AsyncValue<List<ChartPoint>>, String>((ref, coinId) {
  final period = ref.watch(selectedChartPeriodProvider);
  return ref.watch(coinChartProvider((coinId: coinId, period: period)));
});
