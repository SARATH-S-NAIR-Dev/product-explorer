import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants/api_constants.dart';
import '../constants/app_strings.dart';
import '../error/exceptions.dart';

/// Configured HTTP client wrapping [Dio] with unified [AppException] mapping.
class DioClient {
  DioClient([Dio? dio]) : _dio = dio ?? _createDio();

  final Dio _dio;

  /// Builds the default [Dio] instance with base URL, timeouts, and logging.
  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    // Log request/response summaries only in debug mode.
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: false,
          responseBody: false,
          logPrint: (obj) => debugPrint(obj.toString()),
        ),
      );
    }

    return dio;
  }

  /// Sends a GET request to [path] and returns the decoded JSON map.
  ///
  /// Throws [NetworkException] or [ServerException] if the call fails.
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: queryParameters,
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException(AppStrings.serverError);
      }
      return data;
    } on DioException catch (e) {
      // Translate Dio-specific errors into app-level data exceptions.
      throw _mapDioException(e);
    }
  }

  /// Maps low-level [DioException] types into [NetworkException] or [ServerException].
  AppException _mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.connectionError:
        return const NetworkException();
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        final message =
            status == 404 ? AppStrings.notFoundError : AppStrings.serverError;
        return ServerException(message, statusCode: status);
      case DioExceptionType.cancel:
        return const ServerException(AppStrings.requestCancelled);
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return const NetworkException();
    }
  }
}
