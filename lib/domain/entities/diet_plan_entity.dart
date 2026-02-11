import 'meal_entity.dart';

enum DietGoal {
  weightLoss,
  weightGain,
  maintenance;

  String get displayName {
    switch (this) {
      case DietGoal.weightLoss:
        return 'Weight Loss';
      case DietGoal.weightGain:
        return 'Weight Gain';
      case DietGoal.maintenance:
        return 'Maintenance';
    }
  }

  static DietGoal fromString(String value) {
    switch (value.toLowerCase()) {
      case 'weight_loss':
      case 'weight loss':
        return DietGoal.weightLoss;
      case 'weight_gain':
      case 'weight gain':
        return DietGoal.weightGain;
      case 'maintenance':
      default:
        return DietGoal.maintenance;
    }
  }
}

class DietPlan {
  final String id;
  final String userId;
  final DietGoal goal;
  final int dailyCalories;
  final double dailyProtein; // grams
  final double dailyCarbs; // grams
  final double dailyFats; // grams
  final Map<MealType, List<MealSuggestion>> mealSuggestions;
  final List<String> generalTips;
  final DateTime createdAt;
  final DateTime validUntil;

  DietPlan({
    required this.id,
    required this.userId,
    required this.goal,
    required this.dailyCalories,
    required this.dailyProtein,
    required this.dailyCarbs,
    required this.dailyFats,
    required this.mealSuggestions,
    required this.generalTips,
    required this.createdAt,
    required this.validUntil,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'goal': goal.name,
      'dailyCalories': dailyCalories,
      'dailyProtein': dailyProtein,
      'dailyCarbs': dailyCarbs,
      'dailyFats': dailyFats,
      'mealSuggestions': mealSuggestions.map(
        (key, value) =>
            MapEntry(key.name, value.map((meal) => meal.toJson()).toList()),
      ),
      'generalTips': generalTips,
      'createdAt': createdAt.toIso8601String(),
      'validUntil': validUntil.toIso8601String(),
    };
  }

  factory DietPlan.fromJson(Map<String, dynamic> json) {
    return DietPlan(
      id: json['id'],
      userId: json['userId'],
      goal: DietGoal.fromString(json['goal']),
      dailyCalories: json['dailyCalories'],
      dailyProtein: json['dailyProtein'].toDouble(),
      dailyCarbs: json['dailyCarbs'].toDouble(),
      dailyFats: json['dailyFats'].toDouble(),
      mealSuggestions: (json['mealSuggestions'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(
          MealType.fromString(key),
          (value as List).map((meal) => MealSuggestion.fromJson(meal)).toList(),
        ),
      ),
      generalTips: List<String>.from(json['generalTips']),
      createdAt: DateTime.parse(json['createdAt']),
      validUntil: DateTime.parse(json['validUntil']),
    );
  }
}

class MealSuggestion {
  final String name;
  final String quantity;
  final int calories;
  final int protein;
  final int carbs;
  final int fats;
  final String description;
  final List<String> alternatives;

  MealSuggestion({
    required this.name,
    required this.quantity,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.description,
    this.alternatives = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'quantity': quantity,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fats': fats,
      'description': description,
      'alternatives': alternatives,
    };
  }

  factory MealSuggestion.fromJson(Map<String, dynamic> json) {
    return MealSuggestion(
      name: json['name'],
      quantity: json['quantity'],
      calories: json['calories'],
      protein: json['protein'],
      carbs: json['carbs'],
      fats: json['fats'],
      description: json['description'],
      alternatives: List<String>.from(json['alternatives'] ?? []),
    );
  }
}

class ChatMessage {
  final String id;
  final String content;
  final bool isUser;
  final DateTime timestamp;
  final String? type; // 'question', 'suggestion', 'plan', 'tip'

  ChatMessage({
    required this.id,
    required this.content,
    required this.isUser,
    required this.timestamp,
    this.type,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'isUser': isUser,
      'timestamp': timestamp.toIso8601String(),
      'type': type,
    };
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'],
      content: json['content'],
      isUser: json['isUser'],
      timestamp: DateTime.parse(json['timestamp']),
      type: json['type'],
    );
  }
}
