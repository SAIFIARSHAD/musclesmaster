
class DietNutrition {
  final double calories;
  final double protein;
  final double carbs;
  final double fat;

  const DietNutrition({
    this.calories = 0,
    this.protein = 0,
    this.carbs = 0,
    this.fat = 0,
  });

  factory DietNutrition.fromJson(Map<String, dynamic> json) {
    double number(dynamic value) =>
        (value as num?)?.toDouble() ?? 0;

    return DietNutrition(
      calories: number(json['calories']),
      protein: number(json['protein']),
      carbs: number(json['carbs']),
      fat: number(json['fat']),
    );
  }
}

class DietFoodItem {
  final String id;
  final String name;
  final String quantity;
  final String? instructions;
  final DietNutrition nutrition;

  const DietFoodItem({
    required this.id,
    required this.name,
    required this.quantity,
    this.instructions,
    required this.nutrition,
  });

  factory DietFoodItem.fromJson(Map<String, dynamic> json) {
    return DietFoodItem(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: json['name']?.toString() ?? '',
      quantity: json['quantity']?.toString() ?? '',
      instructions: json['instructions']?.toString(),
      nutrition: DietNutrition.fromJson(json),
    );
  }
}

class DietMeal {
  final String id;
  final String mealType;
  final String? time;
  final List<DietFoodItem> foodItems;
  final String? notes;

  const DietMeal({
    required this.id,
    required this.mealType,
    this.time,
    this.foodItems = const [],
    this.notes,
  });

  factory DietMeal.fromJson(Map<String, dynamic> json) {
    return DietMeal(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      mealType: json['mealType']?.toString() ?? '',
      time: json['time']?.toString(),
      foodItems: (json['foodItems'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(DietFoodItem.fromJson)
          .toList(),
      notes: json['notes']?.toString(),
    );
  }
}

class DietDay {
  final int dayOfWeek;
  final String? title;
  final List<DietMeal> meals;
  final DietNutrition nutritionSummary;
  final String? trainerNotes;

  const DietDay({
    required this.dayOfWeek,
    this.title,
    this.meals = const [],
    required this.nutritionSummary,
    this.trainerNotes,
  });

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

  factory DietDay.fromJson(Map<String, dynamic> json) {
    return DietDay(
      dayOfWeek: (json['dayOfWeek'] as num?)?.toInt() ?? 1,
      title: json['title']?.toString(),
      meals: (json['meals'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(DietMeal.fromJson)
          .toList(),
      nutritionSummary: DietNutrition.fromJson(
        json['nutritionSummary'] is Map<String, dynamic>
            ? json['nutritionSummary']
            : {},
      ),
      trainerNotes: json['trainerNotes']?.toString(),
    );
  }
}

class DietPlanMember {
  final String id;
  final String name;
  final String memberCode;
  final String? email;
  final String? mobile;

  const DietPlanMember({
    required this.id,
    required this.name,
    this.memberCode = '',
    this.email,
    this.mobile,
  });

  factory DietPlanMember.fromJson(dynamic json) {
    if (json is! Map) {
      return const DietPlanMember(
        id: '',
        name: 'Unknown Member',
      );
    }

    final data = Map<String, dynamic>.from(json);

    final firstName =
        data['firstName']?.toString().trim() ?? '';

    final lastName =
        data['lastName']?.toString().trim() ?? '';

    final fullName = '$firstName $lastName'.trim();

    final name = fullName.isNotEmpty
        ? fullName
        : data['name']?.toString().trim();

    return DietPlanMember(
      id: (data['_id'] ?? data['id'] ?? '').toString(),
      name: name?.isNotEmpty == true
          ? name!
          : 'Unknown Member',
      memberCode: data['memberId']?.toString() ?? '',
      email: data['email']?.toString(),
      mobile: data['mobile']?.toString(),
    );
  }
}

class DietPlan {
  final String id;
  final String memberId;
  final String memberName;

  // All members currently assigned to this diet plan group.
  final List<DietPlanMember> assignedMembers;

  final String name;
  final String? description;
  final DateTime? startDate;
  final DateTime? endDate;
  final DietNutrition targetNutrition;
  final List<DietDay> days;
  final String status;
  final DateTime? createdAt;

  const DietPlan({
    required this.id,
    required this.memberId,
    required this.memberName,
    this.assignedMembers = const [],
    required this.name,
    this.description,
    this.startDate,
    this.endDate,
    required this.targetNutrition,
    this.days = const [],
    required this.status,
    this.createdAt,
  });

  int get totalMeals =>
      days.fold(0, (total, day) => total + day.meals.length);

  int get totalFoodItems => days.fold(
        0,
        (total, day) =>
            total +
            day.meals.fold(
              0,
              (mealTotal, meal) =>
                  mealTotal + meal.foodItems.length,
            ),
      );

  factory DietPlan.fromJson(Map<String, dynamic> json) {
    final member = DietPlanMember.fromJson(json['memberId']);

    final assignedMembers =
        (json['assignedMembers'] as List? ?? [])
            .whereType<Map>()
            .map(
              (item) => DietPlanMember.fromJson(
                Map<String, dynamic>.from(item),
              ),
            )
            .where((member) => member.id.isNotEmpty)
            .toList();

    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      return DateTime.tryParse(value.toString());
    }

    return DietPlan(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      memberId: member.id.isNotEmpty
          ? member.id
          : json['memberId']?.toString() ?? '',
      memberName: member.name,
      assignedMembers: assignedMembers,
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      startDate: parseDate(json['startDate']),
      endDate: parseDate(json['endDate']),
      targetNutrition: DietNutrition.fromJson(
        json['targetNutrition'] is Map<String, dynamic>
            ? json['targetNutrition']
            : {},
      ),
      days: (json['days'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(DietDay.fromJson)
          .toList(),
      status: json['status']?.toString() ?? 'INACTIVE',
      createdAt: parseDate(json['createdAt']),
    );
  }
}
