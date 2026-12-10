
import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import 'diet_model.dart';

class DietService {
  static Future<DietPlan?> getMyDietPlan() async {
    try {
      final response = await ApiClient.dio.get('diets/my-plan');

      final responseData = response.data;

      if (responseData is! Map<String, dynamic>) {
        throw Exception('Invalid server response');
      }

      if (responseData['success'] != true) {
        throw Exception(
          responseData['message'] ?? 'Failed to fetch diet plan',
        );
      }

      final data = responseData['data'];

      if (data == null) {
        return null;
      }

      if (data is! Map<String, dynamic>) {
        throw Exception('Invalid diet plan data');
      }

      return DietPlan.fromJson(data);
    } on DioException catch (error) {
      final apiError = error.error;

      if (apiError is ApiException) {
        throw Exception(apiError.message);
      }

      throw Exception(
        error.message ?? 'Unable to connect to server',
      );
    } catch (error) {
      rethrow;
    }
  }
}
