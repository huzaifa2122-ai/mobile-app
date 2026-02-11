import '../../domain/entities/user_profile_entity.dart';
import '../../domain/entities/diet_plan_entity.dart';
import '../../domain/entities/meal_entity.dart';

class DietPlanningService {
  // Generate a personalized diet plan based on user profile
  DietPlan generateDietPlan(UserProfile userProfile) {
    final dailyCalories = userProfile.dailyCalorieTarget;
    final dailyProtein = userProfile.dailyProteinTarget;
    final dailyCarbs = userProfile.dailyCarbTarget;
    final dailyFats = userProfile.dailyFatTarget;

    // Generate meal suggestions based on user preferences and goals
    final mealSuggestions = _generateMealSuggestions(userProfile);

    // Generate general tips
    final generalTips = _generateGeneralTips(userProfile);

    return DietPlan(
      id: 'plan_${userProfile.id}_${DateTime.now().millisecondsSinceEpoch}',
      userId: userProfile.id,
      goal: DietGoal.fromString(userProfile.goal),
      dailyCalories: dailyCalories,
      dailyProtein: dailyProtein,
      dailyCarbs: dailyCarbs,
      dailyFats: dailyFats,
      mealSuggestions: mealSuggestions,
      generalTips: generalTips,
      createdAt: DateTime.now(),
      validUntil: DateTime.now().add(
        const Duration(days: 30),
      ), // Valid for 30 days
    );
  }

  Map<MealType, List<MealSuggestion>> _generateMealSuggestions(
    UserProfile userProfile,
  ) {
    final suggestions = <MealType, List<MealSuggestion>>{};

    // Breakfast suggestions
    suggestions[MealType.breakfast] = [
      MealSuggestion(
        name: 'Oatmeal with Fruits',
        quantity: '1 bowl (200g)',
        calories: 250,
        protein: 8,
        carbs: 45,
        fats: 5,
        description: 'High-fiber breakfast to start your day',
        alternatives: [
          'Whole grain toast with avocado',
          'Greek yogurt with berries',
        ],
      ),
      MealSuggestion(
        name: 'Eggs with Whole Grain Toast',
        quantity: '2 eggs + 2 slices',
        calories: 320,
        protein: 18,
        carbs: 25,
        fats: 15,
        description: 'Protein-rich breakfast for muscle maintenance',
        alternatives: [
          'Scrambled eggs with vegetables',
          'Omelette with spinach',
        ],
      ),
    ];

    // Lunch suggestions
    suggestions[MealType.lunch] = [
      MealSuggestion(
        name: 'Grilled Chicken Salad',
        quantity: '200g chicken + mixed greens',
        calories: 350,
        protein: 35,
        carbs: 15,
        fats: 18,
        description: 'Lean protein with vegetables',
        alternatives: ['Turkey breast salad', 'Tuna salad'],
      ),
      MealSuggestion(
        name: 'Brown Rice with Vegetables',
        quantity: '150g rice + 200g vegetables',
        calories: 280,
        protein: 6,
        carbs: 55,
        fats: 3,
        description: 'Carb-focused meal for energy',
        alternatives: ['Quinoa bowl', 'Sweet potato with vegetables'],
      ),
    ];

    // Snack suggestions
    suggestions[MealType.snack] = [
      MealSuggestion(
        name: 'Greek Yogurt',
        quantity: '200g',
        calories: 150,
        protein: 15,
        carbs: 8,
        fats: 5,
        description: 'Protein-rich snack',
        alternatives: ['Cottage cheese', 'Protein shake'],
      ),
      MealSuggestion(
        name: 'Apple with Almonds',
        quantity: '1 apple + 10 almonds',
        calories: 180,
        protein: 4,
        carbs: 25,
        fats: 10,
        description: 'Healthy fats and fiber',
        alternatives: ['Banana with walnuts', 'Pear with pistachios'],
      ),
    ];

    // Dinner suggestions
    suggestions[MealType.dinner] = [
      MealSuggestion(
        name: 'Baked Salmon with Quinoa',
        quantity: '150g salmon + 100g quinoa',
        calories: 420,
        protein: 30,
        carbs: 30,
        fats: 20,
        description: 'Omega-3 rich dinner',
        alternatives: [
          'Grilled fish with brown rice',
          'Chicken breast with sweet potato',
        ],
      ),
      MealSuggestion(
        name: 'Vegetable Stir Fry with Tofu',
        quantity: '200g vegetables + 150g tofu',
        calories: 280,
        protein: 18,
        carbs: 25,
        fats: 12,
        description: 'Plant-based protein option',
        alternatives: ['Lentil curry', 'Chickpea salad'],
      ),
    ];

    return suggestions;
  }

  List<String> _generateGeneralTips(UserProfile userProfile) {
    final tips = <String>[];

    switch (userProfile.goal) {
      case 'weight_loss':
        tips.addAll([
          'Aim for a 500 calorie deficit per day for sustainable weight loss',
          'Focus on protein-rich foods to maintain muscle mass',
          'Include plenty of vegetables in every meal',
          'Stay hydrated - drink at least 8 glasses of water daily',
          'Consider adding cardio exercises 3-4 times per week',
        ]);
        break;
      case 'weight_gain':
        tips.addAll([
          'Aim for a 300-500 calorie surplus per day',
          'Focus on nutrient-dense foods for healthy weight gain',
          'Include strength training to build muscle',
          'Eat every 3-4 hours to maximize calorie intake',
          'Choose calorie-dense healthy foods like nuts, avocados, and whole grains',
        ]);
        break;
      case 'maintenance':
        tips.addAll([
          'Maintain consistent calorie intake',
          'Balance your macronutrients appropriately',
          'Continue your regular exercise routine',
          'Monitor your weight weekly',
          'Adjust calories if you notice changes in weight',
        ]);
        break;
    }

    // Activity level specific tips
    if (userProfile.activityLevel == 'sedentary') {
      tips.add('Consider increasing daily activity with short walks');
    } else if (userProfile.activityLevel == 'very_active' ||
        userProfile.activityLevel == 'extremely_active') {
      tips.add(
        'Ensure adequate carbohydrate intake to fuel your active lifestyle',
      );
    }

    // Diet preference specific tips
    if (userProfile.dietPreference.toLowerCase().contains('veg')) {
      tips.add(
        'Include a variety of plant-based proteins like lentils, beans, and tofu',
      );
    }

    return tips;
  }

  // Analyze current nutrition vs goals
  Map<String, dynamic> analyzeNutritionProgress(
    UserProfile userProfile,
    List<Meal> todaysMeals,
  ) {
    final dailyNutrition = DailyNutrition.fromMeals(
      DateTime.now(),
      todaysMeals,
    );

    final calorieProgress =
        dailyNutrition.totalCalories / userProfile.dailyCalorieTarget;
    final proteinProgress =
        dailyNutrition.totalProtein / userProfile.dailyProteinTarget;
    final carbProgress =
        dailyNutrition.totalCarbs / userProfile.dailyCarbTarget;
    final fatProgress = dailyNutrition.totalFats / userProfile.dailyFatTarget;

    final insights = <String>[];

    // Calorie analysis
    if (calorieProgress < 0.8) {
      insights.add(
        'You\'re below your calorie target. Consider adding more nutritious foods.',
      );
    } else if (calorieProgress > 1.1) {
      insights.add(
        'You\'re over your calorie target. Consider lighter meals for the rest of the day.',
      );
    }

    // Protein analysis
    if (proteinProgress < 0.7) {
      insights.add('Increase protein intake to support your goals.');
    } else if (proteinProgress > 1.2) {
      insights.add('Great protein intake! Keep it up.');
    }

    // Meal balance analysis
    final breakfastMeals = todaysMeals
        .where((m) => m.mealType == MealType.breakfast)
        .length;
    final lunchMeals = todaysMeals
        .where((m) => m.mealType == MealType.lunch)
        .length;
    final dinnerMeals = todaysMeals
        .where((m) => m.mealType == MealType.dinner)
        .length;

    if (breakfastMeals == 0) {
      insights.add(
        'Don\'t skip breakfast! Start your day with a nutritious meal.',
      );
    }
    if (lunchMeals == 0) {
      insights.add('Remember to have lunch to maintain energy levels.');
    }
    if (dinnerMeals == 0) {
      insights.add('Plan a balanced dinner to end your day right.');
    }

    return {
      'calorieProgress': calorieProgress,
      'proteinProgress': proteinProgress,
      'carbProgress': carbProgress,
      'fatProgress': fatProgress,
      'insights': insights,
      'mealsLogged': todaysMeals.length,
    };
  }
}
