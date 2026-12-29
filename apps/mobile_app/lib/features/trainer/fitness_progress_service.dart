
import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import 'fitness_progress_model.dart';

class FitnessProgressService {
  static const String _endpoint = 'fitness-progress';

  /// Trainer/Admin: Record fitness progress for a member.
  static Future<FitnessProgress> createProgress({
    required String memberId,
    required double weight,
    double? height,
    double? bodyFatPercentage,
    Map<String, dynamic>? measurements,
    String? fitnessGoal,
    double? targetWeight,
    String? notes,
    DateTime? recordedAt,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '$_endpoint/member/$memberId',
        data: {
          'weight': weight,
          if (height != null) 'height': height,
          if (bodyFatPercentage != null)
            'bodyFatPercentage': bodyFatPercentage,
          if (measurements != null) 'measurements': measurements,
          if (fitnessGoal != null) 'fitnessGoal': fitnessGoal,
          if (targetWeight != null) 'targetWeight': targetWeight,
          if (notes != null) 'notes': notes,
          if (recordedAt != null)
            'recordedAt': recordedAt.toIso8601String(),
        },
      );

      final responseData = response.data;

      if (responseData is! Map ||
          responseData['success'] != true ||
          responseData['data'] is! Map) {
        throw ApiException(
          message: responseData is Map
              ? responseData['message']?.toString() ??
                  'Unable to save fitness progress.'
              : 'Invalid fitness progress response.',
        );
      }

      return FitnessProgress.fromJson(
        Map<String, dynamic>.from(responseData['data']),
      );
    } on DioException catch (error) {
      final apiError = error.error;
      if (apiError is ApiException) rethrow;
      throw ApiException.fromDio(error);
    }
  }

  /// Member: Get logged-in member's fitness progress history.
  static Future<List<FitnessProgress>> getMyProgress() async {
    try {
      final response = await ApiClient.dio.get(
        '$_endpoint/me',
      );

      return _parseProgressList(response.data);
    } on DioException catch (error) {
      final apiError = error.error;
      if (apiError is ApiException) rethrow;
      throw ApiException.fromDio(error);
    }
  }

  /// Trainer/Admin: Get a particular member's fitness progress history.
  static Future<List<FitnessProgress>> getMemberProgress(
    String memberId,
  ) async {
    try {
      final response = await ApiClient.dio.get(
        '$_endpoint/member/$memberId',
      );

      return _parseProgressList(response.data);
    } on DioException catch (error) {
      final apiError = error.error;
      if (apiError is ApiException) rethrow;
      throw ApiException.fromDio(error);
    }
  }

  static List<FitnessProgress> _parseProgressList(dynamic responseData) {
    if (responseData is! Map ||
        responseData['success'] != true ||
        responseData['data'] is! List) {
      throw ApiException(
        message: responseData is Map
            ? responseData['message']?.toString() ??
                'Unable to fetch fitness progress.'
            : 'Invalid fitness progress response.',
      );
    }

    return (responseData['data'] as List)
        .whereType<Map>()
        .map(
          (item) => FitnessProgress.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }
}
