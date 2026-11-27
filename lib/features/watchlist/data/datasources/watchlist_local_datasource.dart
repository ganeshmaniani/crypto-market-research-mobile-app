import '../../../../app/constants/app_constants.dart';
import '../../../../core/storage/shared_pref_service.dart';

abstract class WatchlistLocalDataSource {
  Future<List<String>> loadWatchlist();
  Future<void> saveWatchlist(List<String> coinIds);
}

class WatchlistLocalDataSourceImpl implements WatchlistLocalDataSource {
  WatchlistLocalDataSourceImpl({required this.sharedPrefService});

  final SharedPrefService sharedPrefService;

  @override
  Future<List<String>> loadWatchlist() async {
    final ids = await sharedPrefService.getStringList(
      AppConstants.watchlistKey,
    );
    if (ids == null) return const [];

    final uniqueIds = <String>{};
    for (final id in ids) {
      final trimmed = id.trim();
      if (trimmed.isNotEmpty) {
        uniqueIds.add(trimmed);
      }
    }
    return uniqueIds.toList();
  }

  @override
  Future<void> saveWatchlist(List<String> coinIds) {
    return sharedPrefService.setStringList(AppConstants.watchlistKey, coinIds);
  }
}
