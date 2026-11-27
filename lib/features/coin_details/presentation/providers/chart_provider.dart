import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/usecases/get_coin_chart_usecase.dart';
import 'coin_detail_provider.dart';

final getCoinChartUseCaseProvider = Provider<GetCoinChartUseCase>((ref) {
  return GetCoinChartUseCase(ref.watch(coinDetailsRepositoryProvider));
});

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
