class AppConstants {
  const AppConstants._();

  static const String appName = 'Crypto Research';
  static const String appVersion = '1.0.0';

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 10);

  static const String watchlistKey = 'watchlist_coin_ids';
}
