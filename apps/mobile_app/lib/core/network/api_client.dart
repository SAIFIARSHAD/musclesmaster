import 'dart:io';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';

class ApiClient {
  ApiClient._();

  static const String baseUrl =
      'https://musclesmaster.onrender.com/api/';
      //'http://192.168.0.100:5000/api/';

  static const String accessTokenKey = 'mm_access_token';
  static const String userIdKey = 'mm_user_id';
  static const String userNameKey = 'mm_user_name';
  static const String userRoleKey = 'mm_user_role';
  static const String memberRecordIdKey = 'mm_member_record_id';
  static const String memberCodeKey = 'mm_member_code';

  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  static PersistCookieJar? _cookieJar;

  static final Dio dio = _createDio();

  static final Dio _refreshDio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  static Future<void>? _refreshFuture;

  static Future<void> initialize() async {
    if (_cookieJar != null) return;

    final directory = await getApplicationSupportDirectory();

    final cookieDirectory = Directory(
      '${directory.path}/mm_cookies',
    );

    if (!await cookieDirectory.exists()) {
      await cookieDirectory.create(recursive: true);
    }

    _cookieJar = PersistCookieJar(
      storage: FileStorage(cookieDirectory.path),
    );

    final cookieManager = CookieManager(_cookieJar!);

    dio.interceptors.insert(0, cookieManager);
    _refreshDio.interceptors.add(cookieManager);
  }

  static Dio _createDio() {
    final client = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    client.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await getAccessToken();

          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] =
                'Bearer $token';
          }

          handler.next(options);
        },
        onError: (error, handler) async {
          final statusCode = error.response?.statusCode;
          final request = error.requestOptions;

          final isRefreshRequest =
              request.path.contains('auth/refresh');

          final alreadyRetried =
              request.extra['retryAfterRefresh'] == true;

          if (statusCode == 401 &&
              !isRefreshRequest &&
              !alreadyRetried) {
            try {
              await _refreshAccessToken();

              final newToken = await getAccessToken();

              if (newToken == null || newToken.isEmpty) {
                throw Exception(
                  'Access token missing after refresh',
                );
              }

              request.headers['Authorization'] =
                  'Bearer $newToken';

              request.extra['retryAfterRefresh'] = true;

              final response = await dio.fetch(request);

              handler.resolve(response);
              return;
            } catch (_) {
              await clearSession();
            }
          }

          final apiError = ApiException.fromDio(error);

          handler.reject(
            DioException(
              requestOptions: request,
              response: error.response,
              type: error.type,
              error: apiError,
              message: apiError.message,
            ),
          );
        },
      ),
    );

    return client;
  }

  static Future<void> _refreshAccessToken() {
    if (_refreshFuture != null) {
      return _refreshFuture!;
    }

    final future = _performRefresh();
    _refreshFuture = future;

    return future.whenComplete(() {
      _refreshFuture = null;
    });
  }

  static Future<void> _performRefresh() async {
    final response = await _refreshDio.post('auth/refresh');

    final responseData = response.data;

    if (responseData is! Map) {
      throw Exception('Invalid refresh response');
    }

    final data = responseData['data'];

    if (data is! Map) {
      throw Exception('Refresh token response data missing');
    }

    final token = data['accessToken'];

    if (token is! String || token.isEmpty) {
      throw Exception('New access token missing');
    }

    await saveAccessToken(token);
  }

  // Access Token
  static Future<void> saveAccessToken(String token) async {
    await _storage.write(
      key: accessTokenKey,
      value: token,
    );
  }

  static Future<String?> getAccessToken() async {
    return _storage.read(key: accessTokenKey);
  }

  static Future<void> clearAccessToken() async {
    await _storage.delete(key: accessTokenKey);
  }

  // User Name
  static Future<void> saveUserName(String name) async {
    await _storage.write(key: userNameKey, value: name);
  }

  static Future<String?> getUserName() async {
    return _storage.read(key: userNameKey);
  }

  static Future<void> clearUserName() async {
    await _storage.delete(key: userNameKey);
  }

  // User Role
  static Future<void> saveUserRole(String role) async {
    await _storage.write(key: userRoleKey, value: role);
  }

  static Future<String?> getUserRole() async {
    return _storage.read(key: userRoleKey);
  }

  static Future<void> clearUserRole() async {
    await _storage.delete(key: userRoleKey);
  }

  // User MongoDB ID
static Future<void> saveUserId(String id) async {
  await _storage.write(
    key: userIdKey,
    value: id,
  );
}

static Future<String?> getUserId() async {
  return _storage.read(key: userIdKey);
}

static Future<void> clearUserId() async {
  await _storage.delete(key: userIdKey);
}

  // Member MongoDB Record ID
  static Future<void> saveMemberRecordId(String id) async {
    await _storage.write(
      key: memberRecordIdKey,
      value: id,
    );
  }

  static Future<String?> getMemberRecordId() async {
    return _storage.read(key: memberRecordIdKey);
  }

  static Future<void> clearMemberRecordId() async {
    await _storage.delete(key: memberRecordIdKey);
  }

  // Human-readable Member Code
  static Future<void> saveMemberCode(String code) async {
    await _storage.write(
      key: memberCodeKey,
      value: code,
    );
  }

  static Future<String?> getMemberCode() async {
    return _storage.read(key: memberCodeKey);
  }

  static Future<void> clearMemberCode() async {
    await _storage.delete(key: memberCodeKey);
  }

  // Clear complete session
  static Future<void> clearSession() async {
    await clearAccessToken();
    await clearUserName();
    await clearUserRole();
    await clearUserId();
    await clearMemberRecordId();
    await clearMemberCode();
    await _cookieJar?.deleteAll();
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException({
    required this.message,
    this.statusCode,
  });

  factory ApiException.fromDio(DioException error) {
    final response = error.response;
    final statusCode = response?.statusCode;

    String message =
        'Something went wrong. Please try again.';

    final data = response?.data;

    if (data is Map) {
      final serverMessage =
          data['message'] ?? data['error'];

      if (serverMessage is String &&
          serverMessage.trim().isNotEmpty) {
        message = serverMessage;
      }
    }

    if (response == null) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          message =
              'Connection timed out. Please try again.';
          break;

        case DioExceptionType.connectionError:
          message =
              'Unable to connect to server. Check your internet connection.';
          break;

        default:
          message = 'Network error. Please try again.';
      }
    }

    return ApiException(
      message: message,
      statusCode: statusCode,
    );
  }

  @override
  String toString() => message;
}
