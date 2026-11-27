import '../../data/models/coin_detail_model.dart';
import '../repositories/coin_details_repository.dart';

class GetCoinDetailUseCase {
  GetCoinDetailUseCase(this.repository);

  final CoinDetailsRepository repository;

  Future<CoinDetail> call(String coinId) {
    return repository.getCoinDetail(coinId);
  }
}
