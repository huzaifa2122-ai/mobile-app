class UserProfile {
  final String id;
  final String name;
  final int age;
  final String gender; // 'male', 'female', 'other'
  final double height; // in cm
  final double weight; // in kg
  final String
  activityLevel; // 'sedentary', 'lightly_active', 'moderately_active', 'very_active', 'extremely_active'
  final String goal; // 'weight_loss', 'weight_gain', 'maintenance'
  final String dietPreference; // 'vegetarian', 'non_vegetarian', 'vegan', etc.
  final List<String> allergies;
  final int workoutDaysPerWeek;
  final double? targetWeight;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.height,
    required this.weight,
    required this.activityLevel,
    required this.goal,
    required this.dietPreference,
    this.allergies = const [],
    this.workoutDaysPerWeek = 0,
    this.targetWeight,
    required this.createdAt,
    required this.updatedAt,
  });

  // Calculate BMR (Basal Metabolic Rate) using Mifflin-St Jeor Equation
  double get bmr {
    if (gender.toLowerCase() == 'male') {
      return 10 * weight + 6.25 * height - 5 * age + 5;
    } else {
      return 10 * weight + 6.25 * height - 5 * age - 161;
    }
  }

  // Calculate TDEE (Total Daily Energy Expenditure)
  double get tdee {
    double activityMultiplier;
    switch (activityLevel) {
      case 'sedentary':
        activityMultiplier = 1.2;
        break;
      case 'lightly_active':
        activityMultiplier = 1.375;
        break;
      case 'moderately_active':
        activityMultiplier = 1.55;
        break;
      case 'very_active':
        activityMultiplier = 1.725;
        break;
      case 'extremely_active':
        activityMultiplier = 1.9;
        break;
      default:
        activityMultiplier = 1.2;
    }
    return bmr * activityMultiplier;
  }

  // Calculate daily calorie target based on goal
  int get dailyCalorieTarget {
    switch (goal) {
      case 'weight_loss':
        return (tdee - 500).round(); // 500 calorie deficit
      case 'weight_gain':
        return (tdee + 300).round(); // 300 calorie surplus
      case 'maintenance':
      default:
        return tdee.round();
    }
  }

  // Calculate daily protein target (g/kg)
  double get dailyProteinTarget {
    switch (goal) {
      case 'weight_loss':
        return weight * 1.6; // 1.6g per kg for weight loss
      case 'weight_gain':
        return weight * 2.2; // 2.2g per kg for muscle gain
      case 'maintenance':
      default:
        return weight * 1.8; // 1.8g per kg for maintenance
    }
  }

  // Calculate daily carb target (40-60% of calories)
  double get dailyCarbTarget {
    return (dailyCalorieTarget * 0.5) /
        4; // 50% of calories from carbs, 4 cal per gram
  }

  // Calculate daily fat target (20-30% of calories)
  double get dailyFatTarget {
    return (dailyCalorieTarget * 0.25) /
        9; // 25% of calories from fat, 9 cal per gram
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'gender': gender,
      'height': height,
      'weight': weight,
      'activityLevel': activityLevel,
      'goal': goal,
      'dietPreference': dietPreference,
      'allergies': allergies,
      'workoutDaysPerWeek': workoutDaysPerWeek,
      'targetWeight': targetWeight,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'],
      name: json['name'],
      age: json['age'],
      gender: json['gender'],
      height: json['height'].toDouble(),
      weight: json['weight'].toDouble(),
      activityLevel: json['activityLevel'],
      goal: json['goal'],
      dietPreference: json['dietPreference'],
      allergies: List<String>.from(json['allergies'] ?? []),
      workoutDaysPerWeek: json['workoutDaysPerWeek'] ?? 0,
      targetWeight: json['targetWeight']?.toDouble(),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  UserProfile copyWith({
    String? id,
    String? name,
    int? age,
    String? gender,
    double? height,
    double? weight,
    String? activityLevel,
    String? goal,
    String? dietPreference,
    List<String>? allergies,
    int? workoutDaysPerWeek,
    double? targetWeight,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      activityLevel: activityLevel ?? this.activityLevel,
      goal: goal ?? this.goal,
      dietPreference: dietPreference ?? this.dietPreference,
      allergies: allergies ?? this.allergies,
      workoutDaysPerWeek: workoutDaysPerWeek ?? this.workoutDaysPerWeek,
      targetWeight: targetWeight ?? this.targetWeight,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
