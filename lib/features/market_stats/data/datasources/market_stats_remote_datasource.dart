import '../../../../app/constants/api_url.dart';
import '../../../../core/api/api_response_helper.dart';
import '../../../../core/api/api_service.dart';
import '../../../../core/error/exceptions.dart';
import '../models/market_stats_model.dart';

abstract class MarketStatsRemoteDataSource {
  Future<MarketStats> getMarketStats();
}

class MarketStatsRemoteDataSourceImpl implements MarketStatsRemoteDataSource {
  MarketStatsRemoteDataSourceImpl({required this.apiService});

  final ApiService apiService;

  @override
  Future<MarketStats> getMarketStats() async {
    final data = await getJsonMapFromApi(
      apiService,
      ApiConstants.marketStatsEndpoint,
    );

    try {
      return MarketStats.fromJson(data);
    } on FormatException catch (e) {
      throw InvalidDataException(e.message);
    } on TypeError {
      throw const InvalidDataException();
    }
  }
}
