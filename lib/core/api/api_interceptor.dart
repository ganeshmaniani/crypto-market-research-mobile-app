import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['Accept'] = 'application/json';
    options.headers['Content-Type'] = 'application/json';

    if (kDebugMode) {
      debugPrint(
        '[API REQUEST] ${options.method.toUpperCase()} ${options.uri}',
      );
    }

    return handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint(
        '[API RESPONSE] [${response.statusCode}] ${response.requestOptions.uri}',
      );
    }

    return handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint(
        '[API ERROR] [${err.response?.statusCode ?? 'NO_STATUS'}] '
        '${err.requestOptions.uri} -> ${err.message}',
      );
    }

    return handler.next(err);
  }
}
