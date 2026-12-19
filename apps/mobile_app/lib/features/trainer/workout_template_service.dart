
import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import 'workout_template_model.dart';

class WorkoutTemplateService {
  /// Fetch workout templates with optional search and pagination.
  static Future<WorkoutTemplateListResponse> getTemplates({
    String? search,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final Map<String, dynamic> queryParameters = {
        'page': page,
        'limit': limit,
      };

      if (search != null && search.trim().isNotEmpty) {
        queryParameters['search'] = search.trim();
      }

      final response = await ApiClient.dio.get(
        'workouts/templates',
        queryParameters: queryParameters,
      );

      final responseData = response.data;

      if (responseData is! Map ||
          responseData['success'] != true ||
          responseData['data'] is! Map) {
        throw ApiException(
          message: 'Unable to fetch workout templates.',
        );
      }

      return WorkoutTemplateListResponse.fromJson(
        Map<String, dynamic>.from(responseData['data']),
      );
    } on DioException catch (error) {
      final apiError = error.error;

      if (apiError is ApiException) {
        throw apiError;
      }

      throw ApiException.fromDio(error);
    }
  }

  /// Fetch a single workout template by ID.
  static Future<WorkoutTemplate> getTemplateById(
    String templateId,
  ) async {
    try {
      final response = await ApiClient.dio.get(
        'workouts/templates/$templateId',
      );

      final responseData = response.data;

      if (responseData is! Map ||
          responseData['success'] != true ||
          responseData['data'] is! Map) {
        throw ApiException(
          message: 'Unable to fetch workout template details.',
        );
      }

      return WorkoutTemplate.fromJson(
        Map<String, dynamic>.from(responseData['data']),
      );
    } on DioException catch (error) {
      final apiError = error.error;

      if (apiError is ApiException) {
        throw apiError;
      }

      throw ApiException.fromDio(error);
    }
  }
}
