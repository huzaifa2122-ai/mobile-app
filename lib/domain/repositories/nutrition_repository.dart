import '../entities/meal_entity.dart';
import '../entities/diet_plan_entity.dart';

abstract class NutritionRepository {
  // Meal operations
  Future<List<Meal>> getMealsForDate(DateTime date);
  Future<List<Meal>> getMealsForDateRange(DateTime startDate, DateTime endDate);
  Future<void> addMeal(Meal meal);
  Future<void> updateMeal(Meal meal);
  Future<void> deleteMeal(String mealId);
  Future<void> deleteMealsForDate(DateTime date);

  // Diet plan operations
  Future<DietPlan?> getCurrentDietPlan(String userId);
  Future<void> saveDietPlan(DietPlan plan);
  Future<void> updateDietPlan(DietPlan plan);
  Future<void> deleteDietPlan(String planId);

  // Chat operations
  Future<List<ChatMessage>> getChatHistory(String userId);
  Future<void> addChatMessage(ChatMessage message);
  Future<void> clearChatHistory(String userId);
}
