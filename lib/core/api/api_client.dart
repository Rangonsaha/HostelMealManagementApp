import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hostel_meal/core/auth/token_storage.dart';
import 'package:hostel_meal/core/config.dart';
import 'package:hostel_meal/core/api/api_exception.dart';

/// Called when an authenticated request comes back 401 (token expired or revoked).
typedef UnauthorizedHandler = void Function();

/// Thin wrapper over Dio: adds the bearer token, and turns every failure into [ApiException].
class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _send(() => _dio.get<dynamic>(path, queryParameters: _clean(query)));

  Future<dynamic> post(String path, {Object? body}) =>
      _send(() => _dio.post<dynamic>(path, data: body ?? const <String, dynamic>{}));

  Future<dynamic> put(String path, {Object? body}) =>
      _send(() => _dio.put<dynamic>(path, data: body ?? const <String, dynamic>{}));

  Future<dynamic> delete(String path) => _send(() => _dio.delete<dynamic>(path));

  Future<dynamic> _send(Future<Response<dynamic>> Function() call) async {
    try {
      final response = await call();
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  static Map<String, dynamic>? _clean(Map<String, dynamic>? query) {
    if (query == null) return null;
    return Map.fromEntries(query.entries.where((e) => e.value != null).map((e) => MapEntry(e.key, e.value.toString())));
  }
}

/// Builds the Dio instance. [tokenOf] returns the current token; [onUnauthorized] runs on a 401
/// for a request that carried a token.
Dio buildDio({
  required String baseUrl,
  required String? Function() tokenOf,
  required UnauthorizedHandler onUnauthorized,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
      headers: {'Accept': 'application/json, application/problem+json'},
    ),
  );
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = tokenOf();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) {
        final hadToken = error.requestOptions.headers.containsKey('Authorization');
        if (error.response?.statusCode == 401 && hadToken) onUnauthorized();
        handler.next(error);
      },
    ),
  );
  // Never add a logging interceptor that prints headers or bodies: they carry tokens,
  // passwords and joining codes.
  return dio;
}

/// Set by the auth layer so the client can report an expired session without a provider cycle.
class UnauthorizedCallback {
  UnauthorizedHandler? handler;
}

final unauthorizedCallbackProvider = Provider<UnauthorizedCallback>((ref) => UnauthorizedCallback());

final apiClientProvider = Provider<ApiClient>((ref) {
  final callback = ref.watch(unauthorizedCallbackProvider);
  final dio = buildDio(
    baseUrl: AppConfig.apiBaseUrl,
    tokenOf: () => ref.read(sessionTokenProvider),
    onUnauthorized: () => callback.handler?.call(),
  );
  ref.onDispose(dio.close);
  return ApiClient(dio);
});
