class AttendanceModel {
  final String id;
  final String attendanceDateKey;
  final DateTime checkInTime;
  final DateTime? checkOutTime;
  final String checkInMethod;
  final String? checkOutMethod;
  final String attendanceStatus;
  final int durationMinutes;
  final bool isManual;
  final String? manualReason;

  const AttendanceModel({
    required this.id,
    required this.attendanceDateKey,
    required this.checkInTime,
    this.checkOutTime,
    required this.checkInMethod,
    this.checkOutMethod,
    required this.attendanceStatus,
    required this.durationMinutes,
    required this.isManual,
    this.manualReason,
  });

  bool get isCheckedIn =>
      attendanceStatus.toLowerCase() == 'checked-in';

  bool get isCompleted =>
      attendanceStatus.toLowerCase() == 'checked-out';

  String get statusLabel {
    if (isCheckedIn) return 'Checked In';
    if (isCompleted) return 'Completed';
    return attendanceStatus;
  }

  factory AttendanceModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return AttendanceModel(
      id: json['_id']?.toString() ?? '',
      attendanceDateKey:
          json['attendanceDateKey']?.toString() ?? '',
      checkInTime: DateTime.parse(
        json['checkInTime'].toString(),
      ).toLocal(),
      checkOutTime: json['checkOutTime'] != null
          ? DateTime.parse(
              json['checkOutTime'].toString(),
            ).toLocal()
          : null,
      checkInMethod:
          json['checkInMethod']?.toString() ?? '',
      checkOutMethod:
          json['checkOutMethod']?.toString(),
      attendanceStatus:
          json['attendanceStatus']?.toString() ?? '',
      durationMinutes:
          (json['durationMinutes'] as num?)?.toInt() ?? 0,
      isManual: json['isManual'] == true,
      manualReason: json['manualReason']?.toString(),
    );
  }

  String get formattedCheckIn {
    return _formatTime(checkInTime);
  }

  String get formattedCheckOut {
    if (checkOutTime == null) return '--';
    return _formatTime(checkOutTime!);
  }

  String get formattedDuration {
    if (isCheckedIn) return 'In progress';

    final hours = durationMinutes ~/ 60;
    final minutes = durationMinutes % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }

    return '${minutes}m';
  }

  String get formattedDate {
    final date = DateTime.parse(attendanceDateKey);
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr',
      'May', 'Jun', 'Jul', 'Aug',
      'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${date.day.toString().padLeft(2, '0')} '
        '${months[date.month - 1]} ${date.year}';
  }

  String get dayName {
    final date = DateTime.parse(attendanceDateKey);

    const days = [
      'Monday', 'Tuesday', 'Wednesday',
      'Thursday', 'Friday', 'Saturday', 'Sunday',
    ];

    return days[date.weekday - 1];
  }

  static String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour % 12 == 0
        ? 12
        : dateTime.hour % 12;

    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = dateTime.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }
}