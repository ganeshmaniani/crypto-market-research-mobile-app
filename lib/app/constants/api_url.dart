import 'package:flutter/foundation.dart';

class ApiConstants {
  const ApiConstants._();

  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl;
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api';
    }
    return 'http://localhost:3000/api';
  }

  static const String coinsEndpoint = '/coins';
  static const String marketStatsEndpoint = '/market-stats';

  static String coinDetailEndpoint(String coinId) => '/coins/$coinId';
  static String coinChartEndpoint(String coinId) => '/coins/$coinId/chart';
}
