
class ExerciseProgress {
  final int dayOfWeek;
  final String exerciseId;
  final String sessionDate;
  final bool isCompleted;
  final DateTime? completedAt;

  ExerciseProgress({
    required this.dayOfWeek,
    required this.exerciseId,
    required this.sessionDate,
    required this.isCompleted,
    this.completedAt,
  });

  factory ExerciseProgress.fromJson(Map<String, dynamic> json) {
    return ExerciseProgress(
      dayOfWeek: (json['dayOfWeek'] as num).toInt(),
      exerciseId: json['exerciseId']?.toString() ?? '',
      sessionDate: json['sessionDate']?.toString() ?? '',
      isCompleted: json['isCompleted'] == true,
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'].toString())
          : null,
    );
  }
}

class WorkoutProgressResponse {
  final String workoutPlanId;
  final String sessionDate;
  final List<ExerciseProgress> exerciseProgress;

  WorkoutProgressResponse({
    required this.workoutPlanId,
    required this.sessionDate,
    required this.exerciseProgress,
  });

  factory WorkoutProgressResponse.fromJson(Map<String, dynamic> json) {
    final rawProgress = json['exerciseProgress'];

    return WorkoutProgressResponse(
      workoutPlanId: json['workoutPlanId']?.toString() ?? '',
      sessionDate: json['sessionDate']?.toString() ?? '',
      exerciseProgress: rawProgress is List
          ? rawProgress
              .whereType<Map>()
              .map(
                (item) => ExerciseProgress.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList()
          : [],
    );
  }
}
