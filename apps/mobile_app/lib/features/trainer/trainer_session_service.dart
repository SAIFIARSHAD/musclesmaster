import '../../core/network/api_client.dart';
import 'trainer_session_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class TrainerSessionService {
  static const String _endpoint = 'trainer-sessions';

/// Fetch all sessions of logged-in trainer.
static Future<List<TrainerSessionModel>> getSessions() async {
  try {
    final response = await ApiClient.dio.get(_endpoint);
    final responseData = response.data;

    debugPrint('TRAINER SESSION API RESPONSE: $responseData');

    if (responseData is! Map ||
        responseData['success'] != true ||
        responseData['data'] is! List) {
      throw ApiException(
        message: 'Unable to fetch training sessions.',
      );
    }

    final sessions = (responseData['data'] as List)
        .whereType<Map>()
        .map(
          (item) => TrainerSessionModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();

    debugPrint('TRAINER SESSIONS COUNT: ${sessions.length}');

    return sessions;
  } on DioException catch (error) {
    final apiError = error.error;
    if (apiError is ApiException) rethrow;
    throw ApiException.fromDio(error);
  }
}

  /// Create a training session.
  static Future<void> createSession({
    required String memberId,
    required String title,
    required String sessionType,
    required DateTime startAt,
    required DateTime endAt,
    String? notes,
  }) async {
    if (startAt.isBefore(endAt) == false) {
      throw ApiException(
        message: 'End time must be later than start time.',
      );
    }

    try {
      final response = await ApiClient.dio.post(
        _endpoint,
        data: {
          'memberId': memberId,
          'title': title.trim(),
          'sessionType': sessionType,
          'startAt': startAt.toIso8601String(),
          'endAt': endAt.toIso8601String(),
          if (notes != null && notes.trim().isNotEmpty)
            'notes': notes.trim(),
        },
      );

      _checkResponse(
        response.data,
        'Unable to schedule training session.',
      );
    } on DioException catch (error) {
      final apiError = error.error;
      if (apiError is ApiException) rethrow;
      throw ApiException.fromDio(error);
    }
  }

  /// Update an existing training session.
  static Future<void> updateSession({
    required String sessionId,
    String? title,
    String? sessionType,
    DateTime? startAt,
    DateTime? endAt,
    String? notes,
  }) async {
    final data = <String, dynamic>{
      if (title != null) 'title': title.trim(),
      if (sessionType != null) 'sessionType': sessionType,
      if (startAt != null) 'startAt': startAt.toIso8601String(),
      if (endAt != null) 'endAt': endAt.toIso8601String(),
      if (notes != null) 'notes': notes.trim(),
    };

    if (data.isEmpty) {
      throw ApiException(
        message: 'Please provide at least one field to update.',
      );
    }

    try {
      final response = await ApiClient.dio.put(
        '$_endpoint/$sessionId',
        data: data,
      );

      _checkResponse(
        response.data,
        'Unable to update training session.',
      );
    } on DioException catch (error) {
      final apiError = error.error;
      if (apiError is ApiException) rethrow;
      throw ApiException.fromDio(error);
    }
  }

  /// Cancel a training session.
  static Future<void> cancelSession(String sessionId) async {
    try {
      final response = await ApiClient.dio.patch(
        '$_endpoint/$sessionId/cancel',
      );

      _checkResponse(
        response.data,
        'Unable to cancel training session.',
      );
    } on DioException catch (error) {
      final apiError = error.error;
      if (apiError is ApiException) rethrow;
      throw ApiException.fromDio(error);
    }
  }

    /// Mark a training session as completed.
  static Future<void> completeSession(String sessionId) async {
    try {
      final response = await ApiClient.dio.patch(
        '$_endpoint/$sessionId/complete',
      );

      _checkResponse(
        response.data,
        'Unable to complete training session.',
      );
    } on DioException catch (error) {
      final apiError = error.error;
      if (apiError is ApiException) rethrow;
      throw ApiException.fromDio(error);
    }
  }

  static void _checkResponse(
    dynamic responseData,
    String fallbackMessage,
  ) {
    if (responseData is! Map ||
        responseData['success'] != true) {
      final message = responseData is Map
          ? responseData['message']?.toString()
          : null;

      throw ApiException(
        message: message?.isNotEmpty == true
            ? message!
            : fallbackMessage,
      );
    }
  }
}
