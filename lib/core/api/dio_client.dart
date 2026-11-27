import 'package:dio/dio.dart';

import '../../app/constants/api_url.dart';
import '../../app/constants/app_constants.dart';
import 'api_interceptor.dart';

class DioClient {
  late final Dio dio;

  DioClient({Dio? customDio}) {
    dio = customDio ??
        Dio(
          BaseOptions(
            baseUrl: ApiConstants.baseUrl,
            connectTimeout: AppConstants.connectTimeout,
            receiveTimeout: AppConstants.receiveTimeout,
            sendTimeout: AppConstants.sendTimeout,
            responseType: ResponseType.json,
          ),
        );

    dio.interceptors.add(ApiInterceptor());
  }
}
