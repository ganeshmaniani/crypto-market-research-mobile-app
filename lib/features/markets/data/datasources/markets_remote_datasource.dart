import '../../../../app/constants/api_url.dart';
import '../../../../core/api/api_response_helper.dart';
import '../../../../core/api/api_service.dart';
import '../models/coin_model.dart';

abstract class MarketsRemoteDataSource {
  Future<List<Coin>> getCoins({
    int page = 1,
    int perPage = 50,
  });
}

class MarketsRemoteDataSourceImpl implements MarketsRemoteDataSource {
  MarketsRemoteDataSourceImpl({required this.apiService});

  final ApiService apiService;

  @override
  Future<List<Coin>> getCoins({
    int page = 1,
    int perPage = 50,
  }) async {
    final data = await getJsonMapFromApi(
      apiService,
      ApiConstants.coinsEndpoint,
      queryParameters: {
        'page': page,
        'per_page': perPage,
      },
    );

    return parseJsonObjectList(
      data['coins'],
      Coin.fromJson,
      invalidMessage: 'Expected a list of coins.',
    );
  }
}
