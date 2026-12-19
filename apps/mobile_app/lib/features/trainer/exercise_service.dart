
import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import 'exercise_model.dart';

class ExerciseService {
  static const String _basePath = 'workouts/exercises';

  /// Fetch exercises with optional search, filters and pagination.
  static Future<ExerciseLibraryResponse> getExercises({
    String? search,
    String? category,
    String? muscleGroup,
    String? equipment,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'page': page,
        'limit': limit,
      };

      if (search != null && search.trim().isNotEmpty) {
        queryParameters['search'] = search.trim();
      }

      if (category != null && category.trim().isNotEmpty) {
        queryParameters['category'] = category.trim();
      }

      if (muscleGroup != null && muscleGroup.trim().isNotEmpty) {
        queryParameters['muscleGroup'] = muscleGroup.trim();
      }

      if (equipment != null && equipment.trim().isNotEmpty) {
        queryParameters['equipment'] = equipment.trim();
      }

      final response = await ApiClient.dio.get(
        _basePath,
        queryParameters: queryParameters,
      );

      final responseData = response.data;

      if (responseData is! Map ||
          responseData['success'] != true ||
          responseData['data'] is! Map) {
        throw ApiException(
          message: responseData is Map
              ? responseData['message']?.toString() ??
                  'Unable to fetch exercises.'
              : 'Invalid exercise library response.',
        );
      }

      return ExerciseLibraryResponse.fromJson(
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

  /// Create a custom exercise.
  /// Backend determines branchId, scope and createdBy.
  static Future<void> createExercise({
    required String name,
    required String category,
    required List<String> muscleGroup,
    List<String> equipment = const [],
    String? description,
    String? instructions,
    String? imageUrl,
  }) async {
    final body = <String, dynamic>{
      'name': name.trim(),
      'category': category.trim(),
      'muscleGroup': muscleGroup,
      'equipment': equipment,
      if (description != null) 'description': description.trim(),
      if (instructions != null) 'instructions': instructions.trim(),
      if (imageUrl != null) 'imageUrl': imageUrl.trim(),
    };

    await _sendMutation(
      () => ApiClient.dio.post(_basePath, data: body),
      'Unable to create exercise.',
    );
  }

  /// Update an existing custom exercise.
  /// Pass only the fields that need to be updated.
  static Future<void> updateExercise({
    required String exerciseId,
    required Map<String, dynamic> fields,
  }) async {
    if (fields.isEmpty) {
      throw ApiException(message: 'No exercise changes provided.');
    }

    await _sendMutation(
      () => ApiClient.dio.put(
        '$_basePath/$exerciseId',
        data: fields,
      ),
      'Unable to update exercise.',
    );
  }

  /// Activate or deactivate a custom exercise.
  static Future<void> updateExerciseStatus({
    required String exerciseId,
    required bool isActive,
  }) async {
    await _sendMutation(
      () => ApiClient.dio.patch(
        '$_basePath/$exerciseId/status',
        data: {'isActive': isActive},
      ),
      'Unable to update exercise status.',
    );
  }

  /// Common response and error handling for mutations.
  static Future<void> _sendMutation(
    Future<Response<dynamic>> Function() request,
    String fallbackMessage,
  ) async {
    try {
      final response = await request();
      final responseData = response.data;

      if (responseData is! Map || responseData['success'] != true) {
        throw ApiException(
          message: responseData is Map
              ? responseData['message']?.toString() ?? fallbackMessage
              : fallbackMessage,
        );
      }
    } on DioException catch (error) {
      final apiError = error.error;

      if (apiError is ApiException) {
        throw apiError;
      }

      throw ApiException.fromDio(error);
    }
  }
}
