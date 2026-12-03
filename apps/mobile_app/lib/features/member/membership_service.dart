
import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import 'membership_model.dart';

class MembershipService {
  MembershipService._();

  static Future<List<MembershipModel>> getMyMemberships({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await ApiClient.dio.get(
        'memberships',
        queryParameters: {
          'page': page,
          'limit': limit,
        },
      );

      final responseData = response.data;

      if (responseData is! Map) {
        throw ApiException(
          message: 'Invalid membership response.',
        );
      }

      if (responseData['success'] != true) {
        throw ApiException(
          message: responseData['message']?.toString() ??
              'Unable to fetch memberships.',
        );
      }

      final data = responseData['data'];

      if (data is! List) {
        throw ApiException(
          message: 'Invalid membership data.',
        );
      }

      return data
          .whereType<Map>()
          .map(
            (item) => MembershipModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    } on DioException catch (error) {
      if (error.error is ApiException) {
        throw error.error as ApiException;
      }

      throw ApiException.fromDio(error);
    }
  }
}
