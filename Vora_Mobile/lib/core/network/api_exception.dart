import 'package:dio/dio.dart';

/// Normalized error thrown by repositories for anything that goes wrong
/// talking to the backend, so BLoCs never need to know about Dio directly.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  factory ApiException.fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          'The connection timed out. Check that the server is reachable.',
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          'Could not reach the server. Check your network connection and '
          'the API base URL.',
        );
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        final data = e.response?.data;
        final serverMessage = _extractMessage(data);
        return ApiException(
          serverMessage ?? 'Request failed (status $status).',
          statusCode: status,
        );
      case DioExceptionType.cancel:
        return const ApiException('Request was cancelled.');
      default:
        return ApiException(e.message ?? 'An unexpected error occurred.');
    }
  }

  static String? _extractMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final candidate = data['message'] ?? data['error'] ?? data['detail'];
      if (candidate is String) return candidate;
    }
    return null;
  }

  @override
  String toString() => message;
}
