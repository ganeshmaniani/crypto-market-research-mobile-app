import '../repositories/watchlist_repository.dart';

class GetWatchlistUseCase {
  GetWatchlistUseCase(this.repository);

  final WatchlistRepository repository;

  Future<List<String>> call() {
    return repository.loadWatchlist();
  }
}
