import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_service.dart';
import '../api/dio_client.dart';
import '../storage/shared_pref_service.dart';

final sharedPrefServiceProvider = Provider<SharedPrefService>((ref) {
  return SharedPrefService();
});

final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient();
});

final apiServiceProvider = Provider<ApiService>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return ApiServiceImpl(dioClient: dioClient);
});
