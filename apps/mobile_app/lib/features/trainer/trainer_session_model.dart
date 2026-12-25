
class TrainerSessionModel {
  final String id;
  final String memberId;
  final String memberName;
  final String memberCode;
  final String title;
  final String sessionType;
  final DateTime startAt;
  final DateTime endAt;
  final String? notes;
  final String status;

  const TrainerSessionModel({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.memberCode,
    required this.title,
    required this.sessionType,
    required this.startAt,
    required this.endAt,
    this.notes,
    required this.status,
  });

  factory TrainerSessionModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final member = json['memberId'];

    String memberName = '';
    String memberCode = '';
    String memberRecordId = '';

    if (member is Map) {
      final firstName = member['firstName']?.toString() ?? '';
      final lastName = member['lastName']?.toString() ?? '';

      memberName = '$firstName $lastName'.trim();
      memberCode = member['memberId']?.toString() ?? '';
      memberRecordId = member['_id']?.toString() ?? '';
    } else if (member != null) {
      memberRecordId = member.toString();
    }

    return TrainerSessionModel(
      id: json['_id']?.toString() ?? '',
      memberId: memberRecordId,
      memberName: memberName,
      memberCode: memberCode,
      title: json['title']?.toString() ?? '',
      sessionType: json['sessionType']?.toString() ?? 'GENERAL',
      startAt: DateTime.tryParse(
            json['startAt']?.toString() ?? '',
          ) ??
          DateTime.now(),
      endAt: DateTime.tryParse(
            json['endAt']?.toString() ?? '',
          ) ??
          DateTime.now(),
      notes: json['notes']?.toString(),
      status: json['status']?.toString() ?? 'SCHEDULED',
    );
  }
}
