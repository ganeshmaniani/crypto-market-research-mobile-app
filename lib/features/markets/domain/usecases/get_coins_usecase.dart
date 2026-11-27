import '../../data/models/coin_model.dart';
import '../repositories/markets_repository.dart';

class GetCoinsUseCase {
  GetCoinsUseCase(this.repository);

  final MarketsRepository repository;

  Future<List<Coin>> call({
    int page = 1,
    int perPage = 50,
  }) {
    return repository.getCoins(
      page: page,
      perPage: perPage,
    );
  }
}
