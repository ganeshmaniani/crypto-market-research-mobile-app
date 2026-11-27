abstract class WatchlistRepository {
  Future<List<String>> loadWatchlist();
  Future<void> saveWatchlist(List<String> coinIds);
}
