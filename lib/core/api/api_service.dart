import 'package:dio/dio.dart';

import 'dio_client.dart';

abstract class ApiService {
  Future<Response<T>> get<T>(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  });
}

class ApiServiceImpl implements ApiService {
  ApiServiceImpl({required this.dioClient});

  final DioClient dioClient;

  @override
  Future<Response<T>> get<T>(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return dioClient.dio.get<T>(
      endpoint,
      queryParameters: queryParameters,
      options: options,
    );
  }
}
