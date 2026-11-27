import '../../data/models/chart_point_model.dart';
import '../repositories/coin_details_repository.dart';

class GetCoinChartUseCase {
  GetCoinChartUseCase(this.repository);

  final CoinDetailsRepository repository;

  Future<List<ChartPoint>> call(
    String coinId, {
    int days = 7,
  }) {
    return repository.getCoinChart(coinId, days: days);
  }
}
