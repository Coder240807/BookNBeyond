import 'package:dio/dio.dart';
import 'package:travel_app/core/network/api_exception.dart.dart';

abstract class BaseRepository {
  Future<T> execute<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e, stack) {
      Error.throwWithStackTrace(_fromDio(e), stack);
    } on ApiException {
      rethrow;
    } catch (e, stack) {
      Error.throwWithStackTrace(
        _error('Something went wrong. Please try again.'),
        stack,
      );
    }
  }

  ApiException _fromDio(DioException e) {
    final status = e.response?.statusCode;
    final message = switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        'The request timed out. Please try again.',
      DioExceptionType.connectionError => 'No internet connection.',
      DioExceptionType.cancel => 'Request cancelled.',
      _ => null,
    };
    if (message != null) return _error(message);

    final error = e.error;
    if (error is ApiException) return error;

    return _error(switch (status) {
      429 => 'Too many attempts. Please wait and try again.',
      int code when code >= 500 => 'Server error. Please try again later.',
      _ => 'Request failed.',
    }, status);
  }

  ApiException _error(String message, [int? status]) =>
      ApiException(statusCode: status, success: false, message: message);
}
