import 'package:dio/dio.dart';

class ServerException implements Exception {
  const ServerException([
    this.message = 'Server error occurred. Please try again.',
    this.statusCode,
  ]);

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class NetworkException implements Exception {
  const NetworkException([
    this.message =
        'Unable to reach the server. Make sure the backend is running.',
  ]);

  final String message;

  @override
  String toString() => message;
}

class ApiTimeoutException implements Exception {
  const ApiTimeoutException([
    this.message = 'Request timed out. Please check your connection and retry.',
  ]);

  final String message;

  @override
  String toString() => message;
}

class InvalidDataException implements Exception {
  const InvalidDataException([
    this.message = 'Received unexpected data from the server.',
  ]);

  final String message;

  @override
  String toString() => message;
}

class CacheException implements Exception {
  const CacheException([
    this.message = 'Failed to access local storage.',
  ]);

  final String message;

  @override
  String toString() => message;
}

Never throwMappedDioException(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      throw const ApiTimeoutException();

    case DioExceptionType.connectionError:
      throw const NetworkException();

    case DioExceptionType.badResponse:
      final statusCode = error.response?.statusCode;
      throw ServerException(
        _resolveHttpMessage(statusCode, error.response?.data),
        statusCode,
      );

    case DioExceptionType.cancel:
      throw const ServerException('Request was cancelled.');

    case DioExceptionType.badCertificate:
    case DioExceptionType.unknown:
      throw const NetworkException('Network error occurred. Please try again.');
  }
}

String _resolveHttpMessage(int? statusCode, dynamic responseData) {
  if (responseData is Map) {
    final raw = responseData['error'] ?? responseData['message'];
    if (raw is String && raw.trim().isNotEmpty) {
      return raw.trim();
    }
  }

  switch (statusCode) {
    case 400:
      return 'Invalid request sent to the server.';
    case 404:
      return 'Requested cryptocurrency data was not found.';
    case 429:
      return 'Rate limit exceeded. Please wait a moment and retry.';
    case 500:
    case 502:
    case 503:
    case 504:
      return 'Server is temporarily unavailable. Please try again.';
    default:
      return statusCode != null
          ? 'Server error ($statusCode). Please try again.'
          : 'Server returned an error response.';
  }
}
