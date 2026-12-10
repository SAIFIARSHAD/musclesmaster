
import '../../core/network/api_client.dart';
import 'trainer_member_model.dart';

class TrainerMembersService {
  Future<List<TrainerMemberModel>> getMyMembers({
    int page = 1,
    int limit = 20,
    String? search,
    String? status,
  }) async {
    final queryParameters = <String, dynamic>{
      'page': page,
      'limit': limit,
    };

    if (search != null && search.trim().isNotEmpty) {
      queryParameters['search'] = search.trim();
    }

    if (status != null && status.isNotEmpty) {
      queryParameters['status'] = status;
    }

    final response = await ApiClient.dio.get(
      'members',
      queryParameters: queryParameters,
    );

    final responseData = response.data;

    if (responseData is! Map) {
      throw Exception('Invalid members response from server.');
    }

    final data = responseData['data'];

    if (data is! List) {
      throw Exception('Members data not found in server response.');
    }

    return data
        .whereType<Map>()
        .map(
          (item) => TrainerMemberModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }
}
