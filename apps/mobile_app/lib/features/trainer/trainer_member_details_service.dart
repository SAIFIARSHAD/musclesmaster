import '../../core/network/api_client.dart';
import '../member/member_profile_model.dart';

class TrainerMemberDetailsService {
  Future<MemberProfileModel> getMemberDetails(String memberId) async {
    if (memberId.trim().isEmpty) {
      throw Exception('Member ID is required.');
    }

    final response = await ApiClient.dio.get(
      'members/${memberId.trim()}',
    );

    final responseData = response.data;

    if (responseData is! Map) {
      throw Exception('Invalid member details response from server.');
    }

    final data = responseData['data'];

    if (data is! Map) {
      throw Exception('Member details not found.');
    }

    return MemberProfileModel.fromJson(
      Map<String, dynamic>.from(data),
    );
  }
}