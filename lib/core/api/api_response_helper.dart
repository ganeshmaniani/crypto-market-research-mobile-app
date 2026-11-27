import 'package:dio/dio.dart';

import '../error/exceptions.dart';
import 'api_service.dart';

Future<Map<String, dynamic>> getJsonMapFromApi(
  ApiService apiService,
  String endpoint, {
  Map<String, dynamic>? queryParameters,
}) async {
  try {
    final response = await apiService.get<dynamic>(
      endpoint,
      queryParameters: queryParameters,
    );

    final statusCode = response.statusCode ?? 200;
    if (statusCode < 200 || statusCode >= 300) {
      throw ServerException(
        'Server error ($statusCode). Please try again.',
        statusCode,
      );
    }

    final data = response.data;
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }

    throw const InvalidDataException();
  } on DioException catch (e) {
    throwMappedDioException(e);
  } on ServerException {
    rethrow;
  } on NetworkException {
    rethrow;
  } on ApiTimeoutException {
    rethrow;
  } on InvalidDataException {
    rethrow;
  } on FormatException catch (e) {
    throw InvalidDataException(e.message);
  } on TypeError {
    throw const InvalidDataException();
  } catch (_) {
    throw const ServerException('An unexpected error occurred. Please try again.');
  }
}

List<T> parseJsonObjectList<T>(
  dynamic rawList,
  T Function(Map<String, dynamic>) fromJson, {
  String invalidMessage = 'Received unexpected data from the server.',
}) {
  if (rawList is! List) {
    throw InvalidDataException(invalidMessage);
  }

  try {
    return rawList.map((item) {
      if (item is Map<String, dynamic>) {
        return fromJson(item);
      }
      if (item is Map) {
        return fromJson(Map<String, dynamic>.from(item));
      }
      throw const FormatException('Expected JSON object item.');
    }).toList();
  } on FormatException catch (e) {
    throw InvalidDataException(e.message);
  } on TypeError {
    throw InvalidDataException(invalidMessage);
  }
}
