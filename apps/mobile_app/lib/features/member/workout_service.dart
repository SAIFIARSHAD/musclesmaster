
import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import 'workout_progress_model.dart';
import 'workout_model.dart';

class WorkoutService {
  static Future<WorkoutPlan?> getMyWorkoutPlan() async {
    try {
      final response = await ApiClient.dio.get(
        'workouts/my-plan',
      );

      final responseData = response.data;

      if (responseData is! Map) {
        throw ApiException(
          message: 'Invalid workout plan response.',
        );
      }

      if (responseData['success'] != true) {
        throw ApiException(
          message: responseData['message']?.toString() ??
              'Unable to fetch workout plan.',
        );
      }

      final data = responseData['data'];

      if (data == null) {
        return null;
      }

      if (data is! Map) {
        throw ApiException(
          message: 'Invalid workout plan data.',
        );
      }

      return WorkoutPlan.fromJson(
        Map<String, dynamic>.from(data),
      );
    } on DioException catch (error) {
      final apiError = error.error;

      if (apiError is ApiException) {
        throw apiError;
      }

      throw ApiException.fromDio(error);
    }
  }


static Future<WorkoutProgressResponse> getMyWorkoutProgress(
  String sessionDate,
) async {
  try {
    final response = await ApiClient.dio.get(
      'workouts/my-progress',
      queryParameters: {
        'sessionDate': sessionDate,
      },
    );

    final responseData = response.data;

    if (responseData is! Map ||
        responseData['success'] != true ||
        responseData['data'] is! Map) {
      throw ApiException(
        message: 'Unable to fetch workout progress.',
      );
    }

    return WorkoutProgressResponse.fromJson(
      Map<String, dynamic>.from(responseData['data']),
    );
  } on DioException catch (error) {
    final apiError = error.error;
    if (apiError is ApiException) throw apiError;
    throw ApiException.fromDio(error);
  }
}

static Future<WorkoutProgressResponse> updateExerciseProgress({
  required int dayOfWeek,
  required String exerciseId,
  required String sessionDate,
  required bool isCompleted,
}) async {
  try {
    final response = await ApiClient.dio.patch(
      'workouts/my-progress',
      data: {
        'dayOfWeek': dayOfWeek,
        'exerciseId': exerciseId,
        'sessionDate': sessionDate,
        'isCompleted': isCompleted,
      },
    );

    final responseData = response.data;

    if (responseData is! Map ||
        responseData['success'] != true ||
        responseData['data'] is! Map) {
      throw ApiException(
        message: 'Unable to update exercise progress.',
      );
    }

    return WorkoutProgressResponse.fromJson(
      Map<String, dynamic>.from(responseData['data']),
    );
  } on DioException catch (error) {
    final apiError = error.error;
    if (apiError is ApiException) throw apiError;
    throw ApiException.fromDio(error);
  }
}

}
