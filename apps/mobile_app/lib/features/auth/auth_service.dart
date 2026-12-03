
import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';

class AuthService {
  AuthService._();

  static Future<void> forgotPassword({
    required String email,
  }) async {
    try {
      await Dio(
  BaseOptions(
    baseUrl: ApiClient.baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 60),
    sendTimeout: const Duration(seconds: 15),
    headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
  ),
).post(
        'auth/forgot-password',
        data: {
          'email': email.trim().toLowerCase(),
        },
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  static Future<String> verifyOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        'auth/verify-otp',
        data: {
          'email': email.trim().toLowerCase(),
          'otp': otp.trim(),
        },
      );

      final data = response.data['data'];

      if (data is! Map ||
          data['verifiedToken'] is! String) {
        throw Exception('Invalid OTP verification response');
      }

      return data['verifiedToken'] as String;
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  static Future<void> resetPassword({
    required String verifiedToken,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      await ApiClient.dio.post(
        'auth/reset-password',
        data: {
          'verifiedToken': verifiedToken,
          'newPassword': newPassword,
          'confirmPassword': confirmPassword,
        },
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
