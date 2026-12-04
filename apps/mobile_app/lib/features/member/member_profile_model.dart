
class MemberProfileModel {
  final String id;
  final String memberCode;
  final String firstName;
  final String lastName;
  final String gender;
  final DateTime? dob;
  final String mobile;
  final String email;
  final String address;
  final String status;

  final double? height;
  final double? weight;
  final double? bmi;
  final String fitnessGoal;
  final List<String> medicalConditions;

  final String branchName;
  final String branchCode;
  final String branchAddress;
  final String branchCity;
  final String branchState;
  final String branchPhone;
  final String branchEmail;

  final String trainerName;
  final String trainerEmail;
  final String trainerMobile;

  final DateTime? createdAt;

  const MemberProfileModel({
    required this.id,
    required this.memberCode,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.dob,
    required this.mobile,
    required this.email,
    required this.address,
    required this.status,
    required this.height,
    required this.weight,
    required this.bmi,
    required this.fitnessGoal,
    required this.medicalConditions,
    required this.branchName,
    required this.branchCode,
    required this.branchAddress,
    required this.branchCity,
    required this.branchState,
    required this.branchPhone,
    required this.branchEmail,
    required this.trainerName,
    required this.trainerEmail,
    required this.trainerMobile,
    required this.createdAt,
  });

  factory MemberProfileModel.fromJson(Map<String, dynamic> json) {
    final member = _map(json['member']);
    final profile = _map(json['profile']);
    final branch = _map(json['branch']);
    final trainer = _map(json['trainer']);

    return MemberProfileModel(
      id: _string(member['_id']),
      memberCode: _string(member['memberId']),
      firstName: _string(member['firstName']),
      lastName: _string(member['lastName']),
      gender: _string(member['gender']),
      dob: _date(member['dob']),
      mobile: _string(member['mobile']),
      email: _string(member['email']),
      address: _string(member['address']),
      status: _string(member['status']),

      height: _number(profile['height']),
      weight: _number(profile['weight']),
      bmi: _number(profile['bmi']),
      fitnessGoal: _string(profile['fitnessGoal']),
      medicalConditions: _stringList(profile['medicalConditions']),

      branchName: _string(branch['name']),
      branchCode: _string(branch['code']),
      branchAddress: _string(branch['address']),
      branchCity: _string(branch['city']),
      branchState: _string(branch['state']),
      branchPhone: _string(branch['phone']),
      branchEmail: _string(branch['email']),

      trainerName: _string(trainer['name']),
      trainerEmail: _string(trainer['email']),
      trainerMobile: _string(trainer['mobile']),

      createdAt: _date(member['createdAt']),
    );
  }

  String get fullName => '$firstName $lastName'.trim();

  String get fullBranchAddress => [
        branchAddress,
        branchCity,
        branchState,
      ].where((value) => value.isNotEmpty).join(', ');

  static Map<String, dynamic> _map(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return {};
  }

  static String _string(dynamic value) {
    return value?.toString() ?? '';
  }

  static double? _number(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }

  static DateTime? _date(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  static List<String> _stringList(dynamic value) {
    if (value is List) {
      return value.map((item) => item.toString()).toList();
    }
    return [];
  }
}
