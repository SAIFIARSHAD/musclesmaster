
import '../../core/network/api_client.dart';
import 'member_profile_model.dart';

class MemberProfileService {
  Future<MemberProfileModel> getMyProfile() async {
    final memberRecordId = await ApiClient.getMemberRecordId();

    if (memberRecordId == null || memberRecordId.isEmpty) {
      throw Exception('Member ID not found. Please login again.');
    }

    final response = await ApiClient.dio.get(
      'members/$memberRecordId',
    );

    final responseData = response.data;

    if (responseData is! Map) {
      throw Exception('Invalid profile response from server.');
    }

    final data = responseData['data'];

    if (data is! Map) {
      throw Exception('Member profile data not found.');
    }

    return MemberProfileModel.fromJson(
      Map<String, dynamic>.from(data),
    );
  }

  Future<void> updateMyProfile({
    required String address,
    required double? height,
    required double? weight,
    required String fitnessGoal,
    required List<String> medicalConditions,
  }) async {
    final memberRecordId = await ApiClient.getMemberRecordId();

    if (memberRecordId == null || memberRecordId.isEmpty) {
      throw Exception('Member ID not found. Please login again.');
    }

    final response = await ApiClient.dio.put(
      'members/$memberRecordId',
      data: {
        'address': address.trim(),
        'height': height,
        'weight': weight,
        'fitnessGoal': fitnessGoal.trim(),
        'medicalConditions': medicalConditions,
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Unable to update profile. Please try again.');
    }
  }
}
