
class TrainerMemberModel {
  final String id;
  final String memberCode;
  final String firstName;
  final String lastName;
  final String mobile;
  final String email;
  final String status;

  const TrainerMemberModel({
    required this.id,
    required this.memberCode,
    required this.firstName,
    required this.lastName,
    required this.mobile,
    required this.email,
    required this.status,
  });

  factory TrainerMemberModel.fromJson(Map<String, dynamic> json) {
    return TrainerMemberModel(
      id: _string(json['_id']),
      memberCode: _string(json['memberId']),
      firstName: _string(json['firstName']),
      lastName: _string(json['lastName']),
      mobile: _string(json['mobile']),
      email: _string(json['email']),
      status: _string(json['status']),
    );
  }

  String get fullName => '$firstName $lastName'.trim();

  static String _string(dynamic value) {
    return value?.toString() ?? '';
  }
}
