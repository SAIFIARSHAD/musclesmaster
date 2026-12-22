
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

  /// Create a new workout template.
  static Future<WorkoutTemplate> createTemplate({
    required String name,
    String? description,
    required List<Map<String, dynamic>> days,
  }) async {
    try {
      final Map<String, dynamic> requestData = {
        'name': name.trim(),
        'days': days,
      };

      if (description != null && description.trim().isNotEmpty) {
        requestData['description'] = description.trim();
      }

      final response = await ApiClient.dio.post(
        'workouts/templates',
        data: requestData,
      );

      final responseData = response.data;

      if (responseData is! Map ||
          responseData['success'] != true ||
          responseData['data'] is! Map) {
        throw ApiException(
          message: 'Unable to create workout template.',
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

  /// Update an existing workout template.
  static Future<WorkoutTemplate> updateTemplate({
    required String templateId,
    String? name,
    String? description,
    List<Map<String, dynamic>>? days,
  }) async {
    try {
      final Map<String, dynamic> requestData = {};

      if (name != null) {
        requestData['name'] = name.trim();
      }

      if (description != null) {
        requestData['description'] = description.trim();
      }

      if (days != null) {
        requestData['days'] = days;
      }

      if (requestData.isEmpty) {
        throw ApiException(
          message: 'No workout template changes provided.',
        );
      }

      final response = await ApiClient.dio.put(
        'workouts/templates/$templateId',
        data: requestData,
      );

      final responseData = response.data;

      if (responseData is! Map ||
          responseData['success'] != true ||
          responseData['data'] is! Map) {
        throw ApiException(
          message: 'Unable to update workout template.',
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
