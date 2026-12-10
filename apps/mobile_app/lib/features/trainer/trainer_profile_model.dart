
class TrainerProfileModel {
  final String id;
  final String name;
  final String email;
  final String mobile;
  final String role;
  final bool isActive;
  final DateTime? createdAt;

  final String branchName;
  final String branchCode;
  final String branchAddress;
  final String branchCity;
  final String branchState;
  final String branchPhone;
  final String branchEmail;
  final bool? branchIsActive;

  const TrainerProfileModel({
    required this.id,
    required this.name,
    required this.email,
    required this.mobile,
    required this.role,
    required this.isActive,
    required this.createdAt,
    required this.branchName,
    required this.branchCode,
    required this.branchAddress,
    required this.branchCity,
    required this.branchState,
    required this.branchPhone,
    required this.branchEmail,
    required this.branchIsActive,
  });

  factory TrainerProfileModel.fromJson(Map<String, dynamic> json) {
    final branch = _map(json['branch']);

    return TrainerProfileModel(
      id: _string(json['id']),
      name: _string(json['name']),
      email: _string(json['email']),
      mobile: _string(json['mobile']),
      role: _string(json['role']),
      isActive: json['isActive'] == true,
      createdAt: _date(json['createdAt']),
      branchName: _string(branch['name']),
      branchCode: _string(branch['code']),
      branchAddress: _string(branch['address']),
      branchCity: _string(branch['city']),
      branchState: _string(branch['state']),
      branchPhone: _string(branch['phone']),
      branchEmail: _string(branch['email']),
      branchIsActive: branch['isActive'] is bool
          ? branch['isActive'] as bool
          : null,
    );
  }

  String get fullBranchAddress {
    return [
      branchAddress,
      branchCity,
      branchState,
    ].where((value) => value.isNotEmpty).join(', ');
  }

  static Map<String, dynamic> _map(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return {};
  }

  static String _string(dynamic value) {
    return value?.toString() ?? '';
  }

  static DateTime? _date(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}
