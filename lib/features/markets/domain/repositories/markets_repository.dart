import '../../data/models/coin_model.dart';

abstract class MarketsRepository {
  Future<List<Coin>> getCoins({
    int page = 1,
    int perPage = 50,
  });
}
