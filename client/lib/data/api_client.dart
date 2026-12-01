import 'package:dio/dio.dart';

import 'auth_store.dart';
import 'format.dart';
import 'media_models.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode, this.offline = false});

  final String message;
  final int? statusCode;
  final bool offline;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient(this.auth) {
    _dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 60),
        headers: const {'Accept': 'application/json'},
      ),
    );
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (auth.baseUrl != null) {
            options.baseUrl = auth.normalizedBaseUrl;
          }
          if (options.extra['skipAuth'] != true && auth.accessToken != null) {
            options.headers['Authorization'] = 'Bearer ${auth.accessToken}';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final status = error.response?.statusCode;
          final already = error.requestOptions.extra['retried'] == true;
          final skip = error.requestOptions.extra['skipAuth'] == true;
          if (status == 401 && !already && !skip) {
            final refreshed = await auth.refreshAccessToken();
            if (refreshed && auth.accessToken != null) {
              final req = error.requestOptions;
              req.extra['retried'] = true;
              req.headers['Authorization'] = 'Bearer ${auth.accessToken}';
              try {
                final retry = await _dio.fetch<dynamic>(req);
                handler.resolve(retry);
                return;
              } catch (_) {
                handler.next(error);
                return;
              }
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  final AuthStore auth;
  late final Dio _dio;

  Future<void> login({
    required String baseUrl,
    required String username,
    required String password,
  }) async {
    final url = normalizeBaseUrl(baseUrl);
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '$url/api/v1/auth/login',
        data: {'username': username, 'password': password},
        options: Options(extra: {'skipAuth': true}),
      );
      final data = response.data ?? {};
      await auth.saveSession(
        url: url,
        access: data['access_token'] as String,
        refresh: data['refresh_token'] as String,
      );
    } on DioException catch (error) {
      throw _mapDio(error, fallback: 'Could not sign in');
    }
  }

  Future<LibraryPage> fetchLibrary({String? type, int page = 1, int pageSize = 100}) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/v1/library',
        queryParameters: {
          if (type != null) 'type': type,
          'page': page,
          'page_size': pageSize,
        },
      );
      return LibraryPage.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDio(error, fallback: 'Could not load library');
    }
  }

  Future<List<MediaItem>> fetchAllLibrary({String? type}) async {
    final first = await fetchLibrary(type: type, page: 1, pageSize: 100);
    final items = [...first.items];
    var page = 1;
    while (items.length < first.total && page < 50) {
      page += 1;
      final next = await fetchLibrary(type: type, page: page, pageSize: 100);
      if (next.items.isEmpty) break;
      items.addAll(next.items);
    }
    return items;
  }

  Future<MediaItem> fetchMedia(String id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/api/v1/media/$id');
      return MediaItem.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDio(error, fallback: 'Could not load item');
    }
  }

  ApiException _mapDio(DioException error, {required String fallback}) {
    final offline = error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.unknown;
    final status = error.response?.statusCode;
    String message = fallback;
    final data = error.response?.data;
    if (data is Map && data['detail'] is String) {
      message = data['detail'] as String;
    } else if (status == 401) {
      message = 'Invalid credentials';
    } else if (offline) {
      message = 'Server unreachable';
    }
    return ApiException(message, statusCode: status, offline: offline);
  }
}
