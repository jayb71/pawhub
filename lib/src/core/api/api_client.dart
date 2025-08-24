import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../api/api_endpoints.dart';

class ApiClient {
  final Dio dio;

  /// Optional async token getter (keeps core package free of provider imports)
  final Future<String?> Function()? tokenGetter;
  final Future<String?> Function()? deviceTokenGetter;

  ApiClient(this.dio, {this.tokenGetter, this.deviceTokenGetter}) {
    dio.options.baseUrl = ApiEndpoints.base;
    dio.options.connectTimeout = const Duration(seconds: 15);
    dio.options.receiveTimeout = const Duration(seconds: 15);

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // retrieve token via provided getter if available
        try {
          final token = tokenGetter != null ? await tokenGetter!() : null;
          final deviceToken =
              deviceTokenGetter != null ? await deviceTokenGetter!() : null;
          if (token != null &&
              token.isNotEmpty &&
              deviceToken != null &&
              deviceToken.isNotEmpty) {
            options.headers['Authorization'] = '$token';
            options.headers['Device-Token'] = '$deviceToken';
          }
        } catch (_) {
          // ignore errors retrieving token; request proceeds without auth
        }
        return handler.next(options);
      },
    ));

    // Add logger in development
    dio.interceptors.add(PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      responseHeader: false,
      compact: true,
    ));
  }

  Future<Response> get(String path,
      {Map<String, dynamic>? queryParameters}) async {
    return dio.get(path, queryParameters: queryParameters);
  }

  Future<Response> post(String path,
      {dynamic data, Map<String, dynamic>? queryParameters}) async {
    return dio.post(path, data: data, queryParameters: queryParameters);
  }
}
