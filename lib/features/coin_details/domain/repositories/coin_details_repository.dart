import '../../data/models/chart_point_model.dart';
import '../../data/models/coin_detail_model.dart';

abstract class CoinDetailsRepository {
  Future<CoinDetail> getCoinDetail(String coinId);

  Future<List<ChartPoint>> getCoinChart(
    String coinId, {
    int days = 7,
  });
}
