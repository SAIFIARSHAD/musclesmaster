
import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import 'member_trainer_session_model.dart';

class MemberTrainerSessionService {
  static Future<List<MemberTrainerSession>> getMySessions() async {
    try {
      final response = await ApiClient.dio.get(
        'trainer-sessions/my-sessions',
      );

      final responseData = response.data;

      if (responseData is! Map ||
          responseData['success'] != true) {
        throw ApiException(
          message: responseData is Map
              ? responseData['message']?.toString() ??
                  'Unable to fetch training sessions.'
              : 'Invalid training sessions response.',
        );
      }

      final data = responseData['data'];

      if (data is! List) {
        throw ApiException(
          message: 'Invalid training sessions data.',
        );
      }

      return data
          .whereType<Map>()
          .map(
            (item) => MemberTrainerSession.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    } on DioException catch (error) {
      final apiError = error.error;

      if (apiError is ApiException) {
        throw apiError;
      }

      throw ApiException.fromDio(error);
    }
  }
}
