import '../../domain/repositories/coin_details_repository.dart';
import '../datasources/coin_details_remote_datasource.dart';
import '../models/chart_point_model.dart';
import '../models/coin_detail_model.dart';

class CoinDetailsRepositoryImpl implements CoinDetailsRepository {
  CoinDetailsRepositoryImpl({required this.remoteDataSource});

  final CoinDetailsRemoteDataSource remoteDataSource;

  @override
  Future<CoinDetail> getCoinDetail(String coinId) {
    return remoteDataSource.getCoinDetail(coinId);
  }

  @override
  Future<List<ChartPoint>> getCoinChart(
    String coinId, {
    int days = 7,
  }) {
    return remoteDataSource.getCoinChart(coinId, days: days);
  }
}
