import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../domain/entities/meal_entity.dart';
import '../../domain/entities/diet_plan_entity.dart';
import '../../domain/repositories/nutrition_repository.dart';

class NutritionRepositoryImpl implements NutritionRepository {
  static const String _mealsKey = 'meals';
  static const String _dietPlanKey = 'diet_plan';
  static const String _chatHistoryKey = 'chat_history';

  @override
  Future<List<Meal>> getMealsForDate(DateTime date) async {
    final allMeals = await _getAllMeals();
    return allMeals
        .where(
          (meal) =>
              meal.date.year == date.year &&
              meal.date.month == date.month &&
              meal.date.day == date.day,
        )
        .toList();
  }

  @override
  Future<List<Meal>> getMealsForDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final allMeals = await _getAllMeals();
    return allMeals
        .where(
          (meal) =>
              meal.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
              meal.date.isBefore(endDate.add(const Duration(days: 1))),
        )
        .toList();
  }

  @override
  Future<void> addMeal(Meal meal) async {
    final meals = await _getAllMeals();
    meals.add(meal);
    await _saveAllMeals(meals);
  }

  @override
  Future<void> updateMeal(Meal meal) async {
    final meals = await _getAllMeals();
    final index = meals.indexWhere((m) => m.id == meal.id);
    if (index != -1) {
      meals[index] = meal;
      await _saveAllMeals(meals);
    }
  }

  @override
  Future<void> deleteMeal(String mealId) async {
    final meals = await _getAllMeals();
    meals.removeWhere((meal) => meal.id == mealId);
    await _saveAllMeals(meals);
  }

  @override
  Future<void> deleteMealsForDate(DateTime date) async {
    final meals = await _getAllMeals();
    meals.removeWhere(
      (meal) =>
          meal.date.year == date.year &&
          meal.date.month == date.month &&
          meal.date.day == date.day,
    );
    await _saveAllMeals(meals);
  }

  @override
  Future<DietPlan?> getCurrentDietPlan(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final planJson = prefs.getString(_dietPlanKey);
    if (planJson != null) {
      try {
        final planMap = json.decode(planJson);
        final plan = DietPlan.fromJson(planMap);
        // Check if plan is still valid
        if (plan.validUntil.isAfter(DateTime.now())) {
          return plan;
        }
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  @override
  Future<void> saveDietPlan(DietPlan plan) async {
    final prefs = await SharedPreferences.getInstance();
    final planJson = json.encode(plan.toJson());
    await prefs.setString(_dietPlanKey, planJson);
  }

  @override
  Future<void> updateDietPlan(DietPlan plan) async {
    await saveDietPlan(plan);
  }

  @override
  Future<void> deleteDietPlan(String planId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_dietPlanKey);
  }

  @override
  Future<List<ChatMessage>> getChatHistory(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final chatJson = prefs.getString(_chatHistoryKey);
    if (chatJson != null) {
      try {
        final chatList = json.decode(chatJson) as List;
        return chatList.map((msg) => ChatMessage.fromJson(msg)).toList();
      } catch (e) {
        return [];
      }
    }
    return [];
  }

  @override
  Future<void> addChatMessage(ChatMessage message) async {
    final history = await getChatHistory(
      message.id.split('_')[0],
    ); // Extract userId from message id
    history.add(message);
    // Keep only last 100 messages
    if (history.length > 100) {
      history.removeRange(0, history.length - 100);
    }
    final prefs = await SharedPreferences.getInstance();
    final chatJson = json.encode(history.map((msg) => msg.toJson()).toList());
    await prefs.setString(_chatHistoryKey, chatJson);
  }

  @override
  Future<void> clearChatHistory(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_chatHistoryKey);
  }

  Future<List<Meal>> _getAllMeals() async {
    final prefs = await SharedPreferences.getInstance();
    final mealsJson = prefs.getString(_mealsKey);
    if (mealsJson != null) {
      try {
        final mealsList = json.decode(mealsJson) as List;
        return mealsList.map((meal) => Meal.fromJson(meal)).toList();
      } catch (e) {
        return [];
      }
    }
    return [];
  }

  Future<void> _saveAllMeals(List<Meal> meals) async {
    final prefs = await SharedPreferences.getInstance();
    final mealsJson = json.encode(meals.map((meal) => meal.toJson()).toList());
    await prefs.setString(_mealsKey, mealsJson);
  }
}
