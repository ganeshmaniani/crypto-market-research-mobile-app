import '../../domain/repositories/markets_repository.dart';
import '../datasources/markets_remote_datasource.dart';
import '../models/coin_model.dart';

class MarketsRepositoryImpl implements MarketsRepository {
  MarketsRepositoryImpl({required this.remoteDataSource});

  final MarketsRemoteDataSource remoteDataSource;

  @override
  Future<List<Coin>> getCoins({
    int page = 1,
    int perPage = 50,
  }) {
    return remoteDataSource.getCoins(
      page: page,
      perPage: perPage,
    );
  }
}
