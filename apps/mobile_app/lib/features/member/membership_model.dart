class MembershipModel {
  final String id;
  final String planName;
  final String planType;
  final int duration;
  final double price;
  final double agreedAmount;
  final DateTime? startDate;
  final DateTime? endDate;
  final String status;
  final String branchName;
  final int freezeDays;

  MembershipModel({
    required this.id,
    required this.planName,
    required this.planType,
    required this.duration,
    required this.price,
    required this.agreedAmount,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.branchName,
    required this.freezeDays,
  });

  factory MembershipModel.fromJson(Map<String, dynamic> json) {
    final plan = json['planId'] is Map
        ? Map<String, dynamic>.from(json['planId'])
        : <String, dynamic>{};

    final branch = json['branchId'] is Map
        ? Map<String, dynamic>.from(json['branchId'])
        : <String, dynamic>{};

    return MembershipModel(
      id: json['_id']?.toString() ?? '',
      planName: plan['planName']?.toString() ?? 'Membership Plan',
      planType: plan['planType']?.toString() ?? '',
      duration: _toInt(plan['duration']),
      price: _toDouble(plan['price']),
      agreedAmount: _toDouble(json['agreedAmount']),
      startDate: _toDate(json['startDate']),
      endDate: _toDate(json['endDate']),
      status: json['status']?.toString() ?? 'UNKNOWN',
      branchName: branch['name']?.toString() ?? '',
      freezeDays: _toInt(json['freezeDays']),
    );
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  static DateTime? _toDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  int? get remainingDays {
    if (endDate == null) return null;

    final today = DateTime.now();
    final todayDate = DateTime.utc(
      today.year,
      today.month,
      today.day,
    );

    final expiryDate = DateTime.utc(
      endDate!.year,
      endDate!.month,
      endDate!.day,
    );

    return expiryDate.difference(todayDate).inDays;
  }

  bool get isActive => status == 'ACTIVE';
  bool get isPending => status == 'PENDING';
  bool get isExpired => status == 'EXPIRED';
  bool get isFrozen => status == 'FROZEN';
// Check expiry based on membership end date
bool get isDateExpired {
  if (endDate == null) return false;

  final today = DateTime.now();
  final todayDate = DateTime(today.year, today.month, today.day);

  final expiryDate = DateTime(
    endDate!.year,
    endDate!.month,
    endDate!.day,
  );

  return expiryDate.isBefore(todayDate);
}

// Final expired status
bool get hasExpired => isExpired || isDateExpired;

// Attendance eligibility
bool get canAccessAttendance =>
    isActive && !hasExpired && !isFrozen;

}

