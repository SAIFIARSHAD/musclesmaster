
import '../../core/network/api_client.dart';
import 'trainer_profile_model.dart';

class TrainerProfileService {
  Future<TrainerProfileModel> getMyProfile() async {
    final response = await ApiClient.dio.get('users/me');

    final responseData = response.data;

    if (responseData is! Map) {
      throw Exception('Invalid profile response from server.');
    }

    final data = responseData['data'];

    if (data is! Map) {
      throw Exception('Trainer profile not found.');
    }

    return TrainerProfileModel.fromJson(
      Map<String, dynamic>.from(data),
    );
  }
}
