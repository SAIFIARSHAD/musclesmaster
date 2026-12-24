
import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import 'diet_plan_model.dart';

class DietPlanService {
  /// Fetch all diet plans assigned to the logged-in trainer.
  static Future<List<DietPlan>> getTrainerDietPlans() async {
    try {
      final response = await ApiClient.dio.get('diets/trainer/my-plans');
      final responseData = response.data;

      if (responseData is! Map ||
          responseData['success'] != true ||
          responseData['data'] is! List) {
        throw ApiException(message: 'Unable to fetch diet plans.');
      }

      return (responseData['data'] as List)
          .whereType<Map>()
          .map((item) => DietPlan.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList();
    } on DioException catch (error) {
      final apiError = error.error;
      if (apiError is ApiException) rethrow;
      throw ApiException.fromDio(error);
    }
  }

  /// Fetch a single diet plan by ID.
  static Future<DietPlan> getDietPlanById(String dietPlanId) async {
    try {
      final response = await ApiClient.dio.get('diets/$dietPlanId');
      final responseData = response.data;

      if (responseData is! Map ||
          responseData['success'] != true ||
          responseData['data'] is! Map) {
        throw ApiException(message: 'Unable to fetch diet plan details.');
      }

      return DietPlan.fromJson(
        Map<String, dynamic>.from(responseData['data']),
      );
    } on DioException catch (error) {
      final apiError = error.error;
      if (apiError is ApiException) rethrow;
      throw ApiException.fromDio(error);
    }
  }

  /// Create one diet plan and assign it to multiple members.
  static Future<void> createDietPlan({
    required List<String> memberIds,
    required String name,
    String? description,
    required DateTime startDate,
    DateTime? endDate,
    required Map<String, dynamic> targetNutrition,
    required List<Map<String, dynamic>> days,
  }) async {
    if (memberIds.isEmpty) {
      throw ApiException(message: 'Please select at least one member.');
    }

    try {
      final response = await ApiClient.dio.post(
        'diets',
        data: {
          'memberIds': memberIds,
          'name': name,
          'description': description,
          'startDate': startDate.toIso8601String(),
          if (endDate != null)
            'endDate': endDate.toIso8601String(),
          'targetNutrition': targetNutrition,
          'days': days,
        },
      );

      _checkResponse(
        response.data,
        'Unable to create diet plan.',
      );
    } on DioException catch (error) {
      final apiError = error.error;
      if (apiError is ApiException) rethrow;
      throw ApiException.fromDio(error);
    }
  }

  /// Update diet plan details and/or assigned members.
  ///
  /// Pass the complete final memberIds list when changing assignments.
  /// Members omitted from this list can be removed by the backend service.
  static Future<void> updateDietPlan({
    required String dietPlanId,
    List<String>? memberIds,
    String? name,
    String? description,
    DateTime? startDate,
    DateTime? endDate,
    Map<String, dynamic>? targetNutrition,
    List<Map<String, dynamic>>? days,
  }) async {
    if (memberIds != null && memberIds.isEmpty) {
      throw ApiException(
        message: 'At least one member must remain assigned.',
      );
    }

    final data = <String, dynamic>{
      if (memberIds != null) 'memberIds': memberIds,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (startDate != null)
        'startDate': startDate.toIso8601String(),
      if (endDate != null)
        'endDate': endDate.toIso8601String(),
      if (targetNutrition != null)
        'targetNutrition': targetNutrition,
      if (days != null) 'days': days,
    };

    if (data.isEmpty) {
      throw ApiException(
        message: 'Please provide at least one field to update.',
      );
    }

    try {
      final response = await ApiClient.dio.put(
        'diets/$dietPlanId',
        data: data,
      );

      _checkResponse(
        response.data,
        'Unable to update diet plan.',
      );
    } on DioException catch (error) {
      final apiError = error.error;
      if (apiError is ApiException) rethrow;
      throw ApiException.fromDio(error);
    }
  }

  /// Common API success response validation.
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
