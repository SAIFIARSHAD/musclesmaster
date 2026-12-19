
class WorkoutTemplateExercise {
  final String id;
  final String name;
  final String? description;
  final int sets;
  final String reps;
  final int restSeconds;
  final String? instructions;

  const WorkoutTemplateExercise({
    required this.id,
    required this.name,
    this.description,
    required this.sets,
    required this.reps,
    required this.restSeconds,
    this.instructions,
  });

  factory WorkoutTemplateExercise.fromJson(
    Map<String, dynamic> json,
  ) {
    return WorkoutTemplateExercise(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      description: json['description']?.toString(),
      sets: (json['sets'] as num?)?.toInt() ?? 0,
      reps: (json['reps'] ?? '').toString(),
      restSeconds:
          (json['restSeconds'] as num?)?.toInt() ?? 60,
      instructions: json['instructions']?.toString(),
    );
  }
}

class WorkoutTemplateDay {
  final int dayOfWeek;
  final String? title;
  final bool isRestDay;
  final List<WorkoutTemplateExercise> exercises;
  final String? trainerNotes;

  const WorkoutTemplateDay({
    required this.dayOfWeek,
    this.title,
    required this.isRestDay,
    required this.exercises,
    this.trainerNotes,
  });

  factory WorkoutTemplateDay.fromJson(
    Map<String, dynamic> json,
  ) {
    final exerciseList =
        json['exercises'] as List<dynamic>? ?? [];

    return WorkoutTemplateDay(
      dayOfWeek:
          (json['dayOfWeek'] as num?)?.toInt() ?? 1,
      title: json['title']?.toString(),
      isRestDay: json['isRestDay'] == true,
      exercises: exerciseList
          .whereType<Map>()
          .map(
            (item) => WorkoutTemplateExercise.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
      trainerNotes: json['trainerNotes']?.toString(),
    );
  }

  String get dayName {
    const names = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    if (dayOfWeek < 1 || dayOfWeek > 7) {
      return 'Day $dayOfWeek';
    }

    return names[dayOfWeek - 1];
  }
}

class WorkoutTemplate {
  final String id;
  final String name;
  final String? description;
  final String createdBy;
  final String createdByName;
  final String createdByRole;
  final String branchId;
  final List<WorkoutTemplateDay> days;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const WorkoutTemplate({
    required this.id,
    required this.name,
    this.description,
    required this.createdBy,
    required this.createdByName,
    required this.createdByRole,
    required this.branchId,
    required this.days,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  factory WorkoutTemplate.fromJson(
    Map<String, dynamic> json,
  ) {
    final dayList = json['days'] as List<dynamic>? ?? [];

    final creator = json['createdBy'];

    final creatorMap = creator is Map
        ? Map<String, dynamic>.from(creator)
        : <String, dynamic>{};

    final branch = json['branchId'];

    final branchMap = branch is Map
        ? Map<String, dynamic>.from(branch)
        : <String, dynamic>{};

    return WorkoutTemplate(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      description: json['description']?.toString(),
      createdBy: creatorMap.isNotEmpty
          ? (creatorMap['_id'] ?? '').toString()
          : (creator ?? '').toString(),
      createdByName:
          (creatorMap['name'] ?? 'Unknown Creator').toString(),
      createdByRole:
          (json['createdByRole'] ?? '').toString(),
      branchId: branchMap.isNotEmpty
          ? (branchMap['_id'] ?? '').toString()
          : (branch ?? '').toString(),
      days: dayList
          .whereType<Map>()
          .map(
            (item) => WorkoutTemplateDay.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
      isActive: json['isActive'] == true,
      createdAt: DateTime.tryParse(
        (json['createdAt'] ?? '').toString(),
      ),
      updatedAt: DateTime.tryParse(
        (json['updatedAt'] ?? '').toString(),
      ),
    );
  }

  bool get isCreatedByBranchAdmin =>
      createdByRole == 'BRANCH_ADMIN';

  bool get isCreatedByTrainer =>
      createdByRole == 'TRAINER';

  int get totalExercises =>
      days.fold(0, (total, day) => total + day.exercises.length);

  int get totalWorkoutDays =>
      days.where((day) => !day.isRestDay).length;
}

class WorkoutTemplatePagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const WorkoutTemplatePagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory WorkoutTemplatePagination.fromJson(
    Map<String, dynamic> json,
  ) {
    return WorkoutTemplatePagination(
      total: (json['total'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 20,
      totalPages:
          (json['totalPages'] as num?)?.toInt() ?? 0,
    );
  }
}

class WorkoutTemplateListResponse {
  final List<WorkoutTemplate> templates;
  final WorkoutTemplatePagination pagination;

  const WorkoutTemplateListResponse({
    required this.templates,
    required this.pagination,
  });

  factory WorkoutTemplateListResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    final templateList =
        json['templates'] as List<dynamic>? ?? [];

    return WorkoutTemplateListResponse(
      templates: templateList
          .whereType<Map>()
          .map(
            (item) => WorkoutTemplate.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
      pagination: WorkoutTemplatePagination.fromJson(
        Map<String, dynamic>.from(
          json['pagination'] as Map? ?? {},
        ),
      ),
    );
  }
}
