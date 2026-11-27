import '../../domain/repositories/watchlist_repository.dart';
import '../datasources/watchlist_local_datasource.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  WatchlistRepositoryImpl({required this.localDataSource});

  final WatchlistLocalDataSource localDataSource;

  @override
  Future<List<String>> loadWatchlist() {
    return localDataSource.loadWatchlist();
  }

  @override
  Future<void> saveWatchlist(List<String> coinIds) {
    return localDataSource.saveWatchlist(coinIds);
  }
}
