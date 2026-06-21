import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/environment.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  @override
  String toString() => message;
}

class ApiClient {
  ApiClient()
    : dio = Dio(
        BaseOptions(
          baseUrl: Environment.apiBaseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 20),
          headers: const {'Accept': 'application/json'},
        ),
      ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = (await SharedPreferences.getInstance()).getString(
            'access_token',
          );
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          final body = error.response?.data;
          final message = body is Map
              ? (body['message'] ?? body['error'] ?? 'Request failed')
                    .toString()
              : error.message ?? 'Unable to connect to the server';
          handler.reject(
            DioException(
              requestOptions: error.requestOptions,
              response: error.response,
              error: ApiException(
                message,
                statusCode: error.response?.statusCode,
              ),
              type: error.type,
            ),
          );
        },
      ),
    );
  }
  final Dio dio;
}
