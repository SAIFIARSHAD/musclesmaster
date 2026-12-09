

class WorkoutTrainer {
  final String id;
  final String name;
  final String email;
  final String mobile;

  const WorkoutTrainer({
    required this.id,
    required this.name,
    required this.email,
    required this.mobile,
  });

  factory WorkoutTrainer.fromJson(dynamic json) {
    if (json is! Map) {
      return const WorkoutTrainer(
        id: '',
        name: '',
        email: '',
        mobile: '',
      );
    }

    return WorkoutTrainer(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
    );
  }
}

class WorkoutExercise {
  final String id;
  final String name;
  final String description;
  final int sets;
  final String reps;
  final int restSeconds;
  final String instructions;

  const WorkoutExercise({
    required this.id,
    required this.name,
    required this.description,
    required this.sets,
    required this.reps,
    required this.restSeconds,
    required this.instructions,
  });

  factory WorkoutExercise.fromJson(Map<String, dynamic> json) {
    return WorkoutExercise(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      sets: int.tryParse(json['sets']?.toString() ?? '') ?? 0,
      reps: json['reps']?.toString() ?? '',
      restSeconds:
          int.tryParse(json['restSeconds']?.toString() ?? '') ?? 0,
      instructions: json['instructions']?.toString() ?? '',
    );
  }
}

class WorkoutDay {
  final int dayOfWeek;
  final String title;
  final bool isRestDay;
  final List<WorkoutExercise> exercises;
  final String trainerNotes;

  const WorkoutDay({
    required this.dayOfWeek,
    required this.title,
    required this.isRestDay,
    required this.exercises,
    required this.trainerNotes,
  });

  factory WorkoutDay.fromJson(Map<String, dynamic> json) {
    final rawExercises = json['exercises'];

    return WorkoutDay(
      dayOfWeek:
          int.tryParse(json['dayOfWeek']?.toString() ?? '') ?? 0,
      title: json['title']?.toString() ?? '',
      isRestDay: json['isRestDay'] == true,
      exercises: rawExercises is List
          ? rawExercises
              .whereType<Map>()
              .map((item) => WorkoutExercise.fromJson(
                    Map<String, dynamic>.from(item),
                  ))
              .toList()
          : [],
      trainerNotes: json['trainerNotes']?.toString() ?? '',
    );
  }
}

class WorkoutPlan {
  final String id;
  final String name;
  final String description;
  final DateTime? startDate;
  final DateTime? endDate;
  final String status;
  final WorkoutTrainer trainer;
  final List<WorkoutDay> days;

  const WorkoutPlan({
    required this.id,
    required this.name,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.trainer,
    required this.days,
  });

  factory WorkoutPlan.fromJson(Map<String, dynamic> json) {
    final rawDays = json['days'];
    final rawTrainer = json['trainerId'];

    return WorkoutPlan(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      startDate: DateTime.tryParse(
        json['startDate']?.toString() ?? '',
      ),
      endDate: DateTime.tryParse(
        json['endDate']?.toString() ?? '',
      ),
      status: json['status']?.toString() ?? '',
      trainer: WorkoutTrainer.fromJson(rawTrainer),
      days: rawDays is List
          ? rawDays
              .whereType<Map>()
              .map((item) => WorkoutDay.fromJson(
                    Map<String, dynamic>.from(item),
                  ))
              .toList()
          : [],
    );
  }
}
