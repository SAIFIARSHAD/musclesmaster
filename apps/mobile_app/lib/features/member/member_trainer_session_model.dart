
class MemberSessionTrainer {
  final String id;
  final String name;
  final String email;
  final String mobile;

  const MemberSessionTrainer({
    required this.id,
    required this.name,
    required this.email,
    required this.mobile,
  });

  factory MemberSessionTrainer.fromJson(dynamic json) {
    if (json is! Map) {
      return const MemberSessionTrainer(
        id: '',
        name: '',
        email: '',
        mobile: '',
      );
    }

    return MemberSessionTrainer(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
    );
  }
}

class MemberTrainerSession {
  final String id;
  final String title;
  final String sessionType;
  final DateTime? startAt;
  final DateTime? endAt;
  final String notes;
  final String status;
  final MemberSessionTrainer trainer;

  const MemberTrainerSession({
    required this.id,
    required this.title,
    required this.sessionType,
    required this.startAt,
    required this.endAt,
    required this.notes,
    required this.status,
    required this.trainer,
  });

  factory MemberTrainerSession.fromJson(
    Map<String, dynamic> json,
  ) {
    return MemberTrainerSession(
      id: json['_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      sessionType: json['sessionType']?.toString() ?? '',
      startAt: DateTime.tryParse(
        json['startAt']?.toString() ?? '',
      ),
      endAt: DateTime.tryParse(
        json['endAt']?.toString() ?? '',
      ),
      notes: json['notes']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      trainer: MemberSessionTrainer.fromJson(
        json['trainerId'],
      ),
    );
  }
}
