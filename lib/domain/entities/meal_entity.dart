enum MealType {
  breakfast,
  lunch,
  snack,
  dinner;

  String get displayName {
    switch (this) {
      case MealType.breakfast:
        return 'Breakfast';
      case MealType.lunch:
        return 'Lunch';
      case MealType.snack:
        return 'Snack';
      case MealType.dinner:
        return 'Dinner';
    }
  }

  static MealType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'breakfast':
        return MealType.breakfast;
      case 'lunch':
        return MealType.lunch;
      case 'snack':
        return MealType.snack;
      case 'dinner':
        return MealType.dinner;
      default:
        return MealType.breakfast;
    }
  }
}

class Meal {
  final String id;
  final String name;
  final String quantity;
  final int calories;
  final int protein; // grams
  final int carbs; // grams
  final int fats; // grams
  final MealType mealType;
  final DateTime date;
  final DateTime createdAt;

  Meal({
    required this.id,
    required this.name,
    required this.quantity,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.mealType,
    required this.date,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fats': fats,
      'mealType': mealType.name,
      'date': date.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      id: json['id'],
      name: json['name'],
      quantity: json['quantity'],
      calories: json['calories'],
      protein: json['protein'] ?? 0,
      carbs: json['carbs'] ?? 0,
      fats: json['fats'] ?? 0,
      mealType: MealType.fromString(json['mealType']),
      date: DateTime.parse(json['date']),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Meal copyWith({
    String? id,
    String? name,
    String? quantity,
    int? calories,
    int? protein,
    int? carbs,
    int? fats,
    MealType? mealType,
    DateTime? date,
    DateTime? createdAt,
  }) {
    return Meal(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fats: fats ?? this.fats,
      mealType: mealType ?? this.mealType,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class DailyNutrition {
  final DateTime date;
  final List<Meal> meals;
  final int totalCalories;
  final int totalProtein;
  final int totalCarbs;
  final int totalFats;

  DailyNutrition({
    required this.date,
    required this.meals,
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFats,
  });

  factory DailyNutrition.fromMeals(DateTime date, List<Meal> meals) {
    final dayMeals = meals
        .where(
          (meal) =>
              meal.date.year == date.year &&
              meal.date.month == date.month &&
              meal.date.day == date.day,
        )
        .toList();

    return DailyNutrition(
      date: date,
      meals: dayMeals,
      totalCalories: dayMeals.fold(0, (sum, meal) => sum + meal.calories),
      totalProtein: dayMeals.fold(0, (sum, meal) => sum + meal.protein),
      totalCarbs: dayMeals.fold(0, (sum, meal) => sum + meal.carbs),
      totalFats: dayMeals.fold(0, (sum, meal) => sum + meal.fats),
    );
  }

  List<Meal> getMealsByType(MealType type) {
    return meals.where((meal) => meal.mealType == type).toList();
  }
}
