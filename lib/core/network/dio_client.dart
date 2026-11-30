import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotus_connect/core/constants/api_constants.dart';
import 'package:lotus_connect/core/errors/exception.dart';
import 'package:lotus_connect/core/network/interceptors/auth_interceptor.dart';
import 'package:lotus_connect/core/network/interceptors/dynamic_base_url_interceptor.dart';
import 'package:lotus_connect/core/network/interceptors/logging_interceptor.dart';
import 'package:lotus_connect/core/network/interceptors/retry_interceptor.dart';
import 'package:lotus_connect/core/network/interceptors/token_refresh_interceptor.dart';
import 'package:lotus_connect/features/settings/application/settings_notifier.dart';

class DioClient {
  DioClient({
    String? baseUrl,
    String? Function()? tokenGetter,
    String Function()? serverHostGetter,
    String Function()? refreshTokenGetter,
    Future<void> Function(String accessToken, String refreshToken)?
        onTokensRefreshed,
    VoidCallback? onRefreshFailed,
    DioFactory? dioFactory,
  }) : _dio = Dio(
          BaseOptions(
            baseUrl: baseUrl ?? ApiConstants.baseUrl,
            connectTimeout: ApiConstants.connectTimeout,
            receiveTimeout: ApiConstants.receiveTimeout,
            headers: {'Content-Type': 'application/json'},
          ),
        ) {
    _dio.interceptors.addAll([
      LoggingInterceptor(),
      if (serverHostGetter != null)
        DynamicBaseUrlInterceptor(getServerHost: serverHostGetter),
      if (tokenGetter != null)
        AuthInterceptor(
          getToken: tokenGetter,
          getTrustedServerHost: serverHostGetter,
        ),
      if (refreshTokenGetter != null &&
          onTokensRefreshed != null &&
          onRefreshFailed != null)
        TokenRefreshInterceptor(
          getRefreshToken: refreshTokenGetter,
          getAccessToken: tokenGetter,
          getServerHost: serverHostGetter,
          onTokensRefreshed: onTokensRefreshed,
          onRefreshFailed: onRefreshFailed,
          dioFactory: dioFactory,
        ),
      RetryInterceptor(dio: _dio),
    ]);
  }

  final Dio _dio;

  /// Exposes the underlying Dio instance.
  Dio get dio => _dio;

  /// Executes a GET request.
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Executes a POST request.
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
      );
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Executes a POST request.
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Executes a PUT request.
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Executes a PATCH request.
  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  AppException _handleDioException(DioException e) {
    var message = 'Network error occurred';
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      message = data['error'] as String? ??
          data['message'] as String? ??
          e.message ??
          message;
    } else if (data is String && data.isNotEmpty) {
      message = data;
    } else if (e.message != null && e.message!.isNotEmpty) {
      message = e.message!;
    }

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return TimeoutException('Connection timed out: $message');
    }

    final statusCode = e.response?.statusCode;
    if (statusCode != null) {
      if (statusCode == 401 || statusCode == 403) {
        return AuthException(message, e);
      }
      if (statusCode == 404) {
        return NotFoundException(message, e);
      }
      if (statusCode == 400 || statusCode == 422) {
        return ValidationException(message, e);
      }
      if (statusCode >= 500) {
        return ServerException(message);
      }
    }

    return NetworkException(
      message,
      statusCode: e.response?.statusCode,
      cause: e,
    );
  }
}

final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient(
    tokenGetter: () => ref.read(settingsNotifierProvider).settings.accessToken,
    serverHostGetter: () =>
        ref.read(settingsNotifierProvider).settings.serverHost,
    refreshTokenGetter: () =>
        ref.read(settingsNotifierProvider).settings.refreshToken,
    onTokensRefreshed: (accessToken, refreshToken) async {
      await ref
          .read(settingsNotifierProvider.notifier)
          .setTokens(accessToken, refreshToken);
    },
    onRefreshFailed: () {
      ref.read(settingsNotifierProvider.notifier).clearTokens();
    },
  );
});
