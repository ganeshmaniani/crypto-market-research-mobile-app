import '../repositories/watchlist_repository.dart';

class SaveWatchlistUseCase {
  SaveWatchlistUseCase(this.repository);

  final WatchlistRepository repository;

  Future<void> call(List<String> coinIds) {
    return repository.saveWatchlist(coinIds);
  }
}
