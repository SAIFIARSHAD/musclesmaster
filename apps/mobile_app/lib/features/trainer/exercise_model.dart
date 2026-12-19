
class Exercise {
  final String id;
  final String name;
  final String? description;
  final String category;
  final List<String> muscleGroup;
  final List<String> equipment;
  final String? instructions;
  final String? imageUrl;
  final String scope;
  final bool isActive;
  final String? createdBy;
  final String? createdByRole;

  const Exercise({
    required this.id,
    required this.name,
    this.description,
    required this.category,
    required this.muscleGroup,
    required this.equipment,
    this.instructions,
    this.imageUrl,
    required this.scope,
    required this.isActive,
    this.createdBy,
    this.createdByRole,
  });

  factory Exercise.fromJson(Map<String, dynamic> json) {
    final creator = json['createdBy'];

    String? creatorId;
    if (creator is Map) {
      creatorId = (creator['_id'] ?? creator['id'])?.toString();
    } else {
      creatorId = creator?.toString();
    }

    return Exercise(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      description: json['description']?.toString(),
      category: (json['category'] ?? '').toString(),
      muscleGroup: (json['muscleGroup'] as List<dynamic>? ?? [])
          .map((item) => item.toString())
          .toList(),
      equipment: (json['equipment'] as List<dynamic>? ?? [])
          .map((item) => item.toString())
          .toList(),
      instructions: json['instructions']?.toString(),
      imageUrl: json['imageUrl']?.toString(),
      scope: (json['scope'] ?? 'BRANCH').toString(),
      isActive: json['isActive'] == true,
      createdBy: creatorId,
      createdByRole: json['createdByRole']?.toString(),
    );
  }
}

class ExercisePagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const ExercisePagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory ExercisePagination.fromJson(Map<String, dynamic> json) {
    return ExercisePagination(
      total: (json['total'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 20,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
    );
  }
}

class ExerciseLibraryResponse {
  final List<Exercise> exercises;
  final ExercisePagination pagination;

  const ExerciseLibraryResponse({
    required this.exercises,
    required this.pagination,
  });

  factory ExerciseLibraryResponse.fromJson(Map<String, dynamic> json) {
    final exerciseList = json['exercises'] as List<dynamic>? ?? [];

    return ExerciseLibraryResponse(
      exercises: exerciseList
          .whereType<Map>()
          .map(
            (item) => Exercise.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
      pagination: ExercisePagination.fromJson(
        Map<String, dynamic>.from(
          json['pagination'] as Map? ?? {},
        ),
      ),
    );
  }
}
