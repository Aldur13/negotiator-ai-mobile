import 'package:dio/dio.dart';

class NegotiatorApiException implements Exception {
  final String message;
  final int? statusCode;

  NegotiatorApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

Dio buildDioClient(String baseUrl) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      // AI generation endpoints (analysis/arguments/counter-tree/strategies/
      // debate/report) can take well over the default timeout.
      receiveTimeout: const Duration(seconds: 60),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onError: (error, handler) {
        final data = error.response?.data;
        String message = error.message ?? 'Network error';
        if (data is Map && data['detail'] != null) {
          message = data['detail'].toString();
        }
        handler.reject(
          DioException(
            requestOptions: error.requestOptions,
            error: NegotiatorApiException(
              message,
              statusCode: error.response?.statusCode,
            ),
            response: error.response,
            type: error.type,
          ),
        );
      },
    ),
  );

  return dio;
}
