import 'package:dio/dio.dart';

import '../constants/api_config.dart';
import 'token_storage.dart';

/// Single shared Dio instance for the whole app: base URL, timeouts, JWT
/// attachment and 401 handling all live here so repositories stay thin.
class DioClient {
  DioClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        contentType: 'application/json',
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await TokenStorage.instance.readToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            // Session expired/invalid: drop the stale token. AuthBloc listens
            // for this via `DioClient.instance.onUnauthorized` and routes the
            // user back to the login screen.
            await TokenStorage.instance.clear();
            _onUnauthorized?.call();
          }
          handler.next(error);
        },
      ),
    );
  }

  static final DioClient instance = DioClient._internal();

  late final Dio _dio;
  Dio get dio => _dio;

  void Function()? _onUnauthorized;

  /// Registered once by the app shell so a 401 anywhere can kick the user
  /// back to /login without every repository knowing about navigation.
  set onUnauthorized(void Function() callback) => _onUnauthorized = callback;
}
