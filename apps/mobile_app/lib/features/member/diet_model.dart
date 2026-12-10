
class DietTrainer {
  final String id;
  final String name;
  final String email;
  final String mobile;

  const DietTrainer({
    required this.id,
    required this.name,
    required this.email,
    required this.mobile,
  });

  factory DietTrainer.fromJson(dynamic json) {
    if (json is! Map) {
      return const DietTrainer(
        id: '',
        name: '',
        email: '',
        mobile: '',
      );
    }

    return DietTrainer(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
    );
  }
}

class DietNutrition {
  final double calories;
  final double protein;
  final double carbs;
  final double fat;

  const DietNutrition({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  factory DietNutrition.fromJson(dynamic json) {
    if (json is! Map) {
      return const DietNutrition(
        calories: 0,
        protein: 0,
        carbs: 0,
        fat: 0,
      );
    }

    double parse(dynamic value) {
      if (value is num) return value.toDouble();
      return double.tryParse(value?.toString() ?? '') ?? 0;
    }

    return DietNutrition(
      calories: parse(json['calories']),
      protein: parse(json['protein']),
      carbs: parse(json['carbs']),
      fat: parse(json['fat']),
    );
  }
}

class DietFoodItem {
  final String id;
  final String name;
  final String quantity;
  final DietNutrition nutrition;
  final String instructions;

  const DietFoodItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.nutrition,
    required this.instructions,
  });

  factory DietFoodItem.fromJson(Map<String, dynamic> json) {
    return DietFoodItem(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      quantity: json['quantity']?.toString() ?? '',
      nutrition: DietNutrition.fromJson(json),
      instructions: json['instructions']?.toString() ?? '',
    );
  }
}

class DietMeal {
  final String id;
  final String mealType;
  final String time;
  final List<DietFoodItem> foodItems;
  final String notes;

  const DietMeal({
    required this.id,
    required this.mealType,
    required this.time,
    required this.foodItems,
    required this.notes,
  });

  factory DietMeal.fromJson(Map<String, dynamic> json) {
    final rawItems = json['foodItems'];

    return DietMeal(
      id: json['_id']?.toString() ?? '',
      mealType: json['mealType']?.toString() ?? '',
      time: json['time']?.toString() ?? '',
      foodItems: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => DietFoodItem.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList()
          : [],
      notes: json['notes']?.toString() ?? '',
    );
  }

  String get displayName {
    switch (mealType) {
      case 'BREAKFAST':
        return 'Breakfast';
      case 'LUNCH':
        return 'Lunch';
      case 'SNACKS':
        return 'Snacks';
      case 'DINNER':
        return 'Dinner';
      default:
        return mealType;
    }
  }
}

class DietDay {
  final int dayOfWeek;
  final String title;
  final List<DietMeal> meals;
  final DietNutrition nutritionSummary;
  final String trainerNotes;

  const DietDay({
    required this.dayOfWeek,
    required this.title,
    required this.meals,
    required this.nutritionSummary,
    required this.trainerNotes,
  });

  factory DietDay.fromJson(Map<String, dynamic> json) {
    final rawMeals = json['meals'];

    return DietDay(
      dayOfWeek:
          int.tryParse(json['dayOfWeek']?.toString() ?? '') ?? 0,
      title: json['title']?.toString() ?? '',
      meals: rawMeals is List
          ? rawMeals
              .whereType<Map>()
              .map(
                (item) => DietMeal.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList()
          : [],
      nutritionSummary: DietNutrition.fromJson(
        json['nutritionSummary'],
      ),
      trainerNotes: json['trainerNotes']?.toString() ?? '',
    );
  }

  String get dayName {
    const weekdays = [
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

    return weekdays[dayOfWeek - 1];
  }
}

class DietPlan {
  final String id;
  final String name;
  final String description;
  final DateTime? startDate;
  final DateTime? endDate;
  final String status;
  final DietTrainer trainer;
  final DietNutrition targetNutrition;
  final List<DietDay> days;

  const DietPlan({
    required this.id,
    required this.name,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.trainer,
    required this.targetNutrition,
    required this.days,
  });

  factory DietPlan.fromJson(Map<String, dynamic> json) {
    final rawDays = json['days'];
    final rawTrainer = json['trainerId'];

    return DietPlan(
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
      trainer: DietTrainer.fromJson(rawTrainer),
      targetNutrition: DietNutrition.fromJson(
        json['targetNutrition'],
      ),
      days: rawDays is List
          ? rawDays
              .whereType<Map>()
              .map(
                (item) => DietDay.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList()
          : [],
    );
  }
}
