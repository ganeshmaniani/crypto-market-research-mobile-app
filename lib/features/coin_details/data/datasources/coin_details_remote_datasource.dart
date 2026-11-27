import '../../../../app/constants/api_url.dart';
import '../../../../core/api/api_response_helper.dart';
import '../../../../core/api/api_service.dart';
import '../../../../core/error/exceptions.dart';
import '../models/chart_point_model.dart';
import '../models/coin_detail_model.dart';

abstract class CoinDetailsRemoteDataSource {
  Future<CoinDetail> getCoinDetail(String coinId);

  Future<List<ChartPoint>> getCoinChart(
    String coinId, {
    int days = 7,
  });
}

class CoinDetailsRemoteDataSourceImpl implements CoinDetailsRemoteDataSource {
  CoinDetailsRemoteDataSourceImpl({required this.apiService});

  final ApiService apiService;

  @override
  Future<CoinDetail> getCoinDetail(String coinId) async {
    final trimmedId = coinId.trim();
    if (trimmedId.isEmpty) {
      throw const InvalidDataException('Coin ID cannot be empty.');
    }

    final data = await getJsonMapFromApi(
      apiService,
      ApiConstants.coinDetailEndpoint(trimmedId),
    );

    try {
      return CoinDetail.fromJson(data);
    } on FormatException catch (e) {
      throw InvalidDataException(e.message);
    } on TypeError {
      throw const InvalidDataException();
    }
  }

  @override
  Future<List<ChartPoint>> getCoinChart(
    String coinId, {
    int days = 7,
  }) async {
    final trimmedId = coinId.trim();
    if (trimmedId.isEmpty) {
      throw const InvalidDataException('Coin ID cannot be empty.');
    }

    final data = await getJsonMapFromApi(
      apiService,
      ApiConstants.coinChartEndpoint(trimmedId),
      queryParameters: {'days': days},
    );

    return parseJsonObjectList(
      data['prices'],
      ChartPoint.fromJson,
      invalidMessage: 'Expected chart price points.',
    );
  }
}
