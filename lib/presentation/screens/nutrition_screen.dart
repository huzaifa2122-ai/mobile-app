import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/entities/meal_entity.dart';
import '../../domain/entities/diet_plan_entity.dart';
import '../../data/repositories/user_profile_repository_impl.dart';
import '../../data/repositories/nutrition_repository_impl.dart';
import 'diet_chatbot_screen.dart';
import 'user_profile_setup_screen.dart';

class NutritionScreen extends StatefulWidget {
  const NutritionScreen({super.key});

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen>
    with TickerProviderStateMixin {
  final UserProfileRepositoryImpl _userProfileRepo =
      UserProfileRepositoryImpl();
  final NutritionRepositoryImpl _nutritionRepo = NutritionRepositoryImpl();
  final ImagePicker _picker = ImagePicker();
  late AnimationController _aiGlowController;

  UserProfile? _userProfile;
  DietPlan? _currentDietPlan;
  List<Meal> _todaysMeals = [];
  bool _isAIScanning = false;
  bool _isLoading = true;

  // Computed values for UI
  double get _totalCalories =>
      _todaysMeals.fold(0.0, (sum, meal) => sum + meal.calories);
  double get _totalProtein =>
      _todaysMeals.fold(0.0, (sum, meal) => sum + meal.protein);
  double get _totalCarbs =>
      _todaysMeals.fold(0.0, (sum, meal) => sum + meal.carbs);
  double get _totalFats =>
      _todaysMeals.fold(0.0, (sum, meal) => sum + meal.fats);

  double get _dailyCalorieGoal =>
      _userProfile?.dailyCalorieTarget.toDouble() ?? 2000.0;
  double get _dailyProteinGoal => _userProfile?.dailyProteinTarget ?? 150.0;
  double get _dailyCarbGoal => _userProfile?.dailyCarbTarget ?? 250.0;
  double get _dailyFatGoal => _userProfile?.dailyFatTarget ?? 67.0;

  @override
  void initState() {
    super.initState();
    _aiGlowController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    _loadData();
  }

  @override
  void dispose() {
    _aiGlowController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      _userProfile = await _userProfileRepo.getUserProfile('default_user');
      _currentDietPlan = await _nutritionRepo.getCurrentDietPlan(
        'default_user',
      );
      _todaysMeals = await _nutritionRepo.getMealsForDate(DateTime.now());

      if (_userProfile == null) {
        // Navigate to profile setup if no profile exists
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const UserProfileSetupScreen()),
          );
          return;
        }
      }
    } catch (e) {
      debugPrint('Error loading data: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF00D4FF)),
        ),
      );
    }

    if (_userProfile == null) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0A0A0A), Color(0xFF1A1A2E)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.account_circle,
                    size: 80,
                    color: Color(0xFF00D4FF),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Welcome to Nutrition Tracker',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Set up your profile to get personalized nutrition recommendations',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const UserProfileSetupScreen(),
                        ),
                      ).then((_) => _loadData());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00D4FF),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Set Up Profile',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0A0A0A), Color(0xFF1A1A2E)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with AI Chatbot button
                    _buildHeader(),
                    const SizedBox(height: 32),

                    // Daily Calorie Goal with AI Scan Button
                    _buildCalorieCard(),
                    const SizedBox(height: 32),

                    // Macronutrients
                    _buildSectionTitle('Macronutrients'),
                    const SizedBox(height: 16),
                    _buildMacronutrientProgress(),
                    const SizedBox(height: 32),

                    // Today's Meals by type
                    _buildSectionTitle('Today\'s Meals'),
                    const SizedBox(height: 16),
                    _buildMealsByType(),
                    const SizedBox(height: 32),

                    // AI Tips
                    if (_todaysMeals.isNotEmpty) ...[
                      _buildSectionTitle('AI Nutrition Insights'),
                      const SizedBox(height: 16),
                      _buildAITips(),
                      const SizedBox(height: 32),
                    ],

                    // Meal Suggestions
                    _buildSectionTitle('Quick Add Suggestions'),
                    const SizedBox(height: 16),
                    _buildMealSuggestions(),

                    const SizedBox(height: 100), // Space for FAB
                  ],
                ),
              ),

              // Floating Action Buttons
              Positioned(
                bottom: 24,
                right: 24,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // AI Scan Button
                    AnimatedBuilder(
                      animation: _aiGlowController,
                      builder: (context, child) {
                        return Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFF00D4FF).withValues(
                                  alpha: 0.8 + 0.2 * _aiGlowController.value,
                                ),
                                const Color(0xFF00FF88).withValues(
                                  alpha: 0.8 + 0.2 * _aiGlowController.value,
                                ),
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00D4FF).withValues(
                                  alpha: 0.3 + 0.2 * _aiGlowController.value,
                                ),
                                blurRadius: 20,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: FloatingActionButton(
                            onPressed: _isAIScanning ? null : _scanFoodWithAI,
                            backgroundColor: Colors.transparent,
                            elevation: 0,
                            child: _isAIScanning
                                ? const CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  )
                                : const Icon(
                                    Icons.camera_alt,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    // Manual Add Button
                    FloatingActionButton(
                      onPressed: _showAddMealDialog,
                      backgroundColor: const Color(0xFFFF6B35),
                      child: const Icon(Icons.add, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nutrition Tracker',
              style: GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              'Track your daily intake',
              style: GoogleFonts.poppins(fontSize: 16, color: Colors.white70),
            ),
          ],
        ),
        IconButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DietChatbotScreen()),
            );
          },
          icon: const Icon(Icons.smart_toy, color: Color(0xFF00D4FF), size: 32),
        ),
      ],
    );
  }

  Widget _buildCalorieCard() {
    final progress = _totalCalories / _dailyCalorieGoal;
    final remaining = _dailyCalorieGoal - _totalCalories;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF00D4FF).withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_totalCalories.toInt()} / ${_dailyCalorieGoal.toInt()} cal',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    remaining > 0
                        ? '${remaining.toInt()} calories remaining'
                        : '${remaining.abs().toInt()} calories over',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: remaining > 0
                          ? Colors.white70
                          : const Color(0xFFFF6B35),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF00D4FF).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.camera_alt,
                  color: Color(0xFF00D4FF),
                  size: 24,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            backgroundColor: Colors.white12,
            valueColor: AlwaysStoppedAnimation<Color>(
              progress > 1.0
                  ? const Color(0xFFFF6B35)
                  : const Color(0xFF00FF88),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }

  Widget _buildMacronutrientProgress() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _buildMacroRow(
            'Protein',
            _totalProtein,
            _dailyProteinGoal,
            const Color(0xFF00D4FF),
          ),
          const SizedBox(height: 16),
          _buildMacroRow(
            'Carbs',
            _totalCarbs,
            _dailyCarbGoal,
            const Color(0xFF00FF88),
          ),
          const SizedBox(height: 16),
          _buildMacroRow(
            'Fats',
            _totalFats,
            _dailyFatGoal,
            const Color(0xFFFF6B35),
          ),
        ],
      ),
    );
  }

  Widget _buildMacroRow(String name, double current, double goal, Color color) {
    final progress = goal > 0 ? (current / goal).clamp(0.0, 1.0) : 0.0;

    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(
            name,
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.white12,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
              const SizedBox(height: 4),
              Text(
                '${current.toInt()}g / ${goal.toInt()}g',
                style: GoogleFonts.poppins(fontSize: 12, color: Colors.white54),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMealsByType() {
    final mealsByType = <MealType, List<Meal>>{};
    for (final meal in _todaysMeals) {
      mealsByType[meal.mealType] = (mealsByType[meal.mealType] ?? [])
        ..add(meal);
    }

    if (mealsByType.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Column(
            children: [
              const Icon(Icons.restaurant, size: 48, color: Colors.white38),
              const SizedBox(height: 16),
              Text(
                'No meals logged today',
                style: GoogleFonts.poppins(fontSize: 16, color: Colors.white54),
              ),
              const SizedBox(height: 8),
              Text(
                'Add your first meal using the + button',
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.white38),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: MealType.values.map((type) {
        final meals = mealsByType[type] ?? [];
        if (meals.isEmpty) return const SizedBox.shrink();

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A2E),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    type.displayName,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _showAddMealDialog(type: type),
                    icon: const Icon(
                      Icons.add,
                      color: Color(0xFF00D4FF),
                      size: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...meals.map((meal) => _buildMealItem(meal)),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMealItem(Meal meal) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A3E),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal.name,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '${meal.calories.toInt()} cal • ${meal.protein.toInt()}g P • ${meal.carbs.toInt()}g C • ${meal.fats.toInt()}g F',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _deleteMeal(meal),
            icon: const Icon(Icons.delete, color: Color(0xFFFF6B35), size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildAITips() {
    if (_currentDietPlan == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF00D4FF).withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb, color: Color(0xFF00FF88), size: 20),
              const SizedBox(width: 8),
              Text(
                'AI Insights',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _currentDietPlan!.generalTips.isNotEmpty
                ? _currentDietPlan!.generalTips.first
                : 'Follow your personalized diet plan for optimal results.',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.white70,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMealSuggestions() {
    if (_currentDietPlan == null || _currentDietPlan!.mealSuggestions.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Text(
            'Chat with AI for personalized meal suggestions',
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.white54),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    // Flatten all meal suggestions from all meal types
    final allSuggestions = <MealSuggestion>[];
    _currentDietPlan!.mealSuggestions.forEach((_, suggestions) {
      allSuggestions.addAll(suggestions);
    });

    return Column(
      children: allSuggestions.map((suggestion) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A2E),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      suggestion.name,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '${suggestion.calories} cal • ${suggestion.protein}g P • ${suggestion.carbs}g C • ${suggestion.fats}g F',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () => _addSuggestedMeal(suggestion),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00D4FF),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Add',
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.white),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  void _showAddMealDialog({MealType? type}) {
    showDialog(
      context: context,
      builder: (_) => AddMealDialog(initialType: type, onMealAdded: _addMeal),
    );
  }

  Future<void> _addMeal(Meal meal) async {
    try {
      await _nutritionRepo.addMeal(meal);
      setState(() {
        _todaysMeals.add(meal);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error adding meal: $e'),
            backgroundColor: const Color(0xFFFF6B35),
          ),
        );
      }
    }
  }

  Future<void> _addSuggestedMeal(MealSuggestion suggestion) async {
    final meal = Meal(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: suggestion.name,
      quantity: suggestion.quantity,
      calories: suggestion.calories,
      protein: suggestion.protein,
      carbs: suggestion.carbs,
      fats: suggestion.fats,
      mealType: MealType.lunch, // Default to lunch
      date: DateTime.now(),
      createdAt: DateTime.now(),
    );

    await _addMeal(meal);
  }

  Future<void> _deleteMeal(Meal meal) async {
    try {
      await _nutritionRepo.deleteMeal(meal.id);
      setState(() {
        _todaysMeals.removeWhere((m) => m.id == meal.id);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting meal: $e'),
            backgroundColor: const Color(0xFFFF6B35),
          ),
        );
      }
    }
  }

  Future<void> _scanFoodWithAI() async {
    setState(() => _isAIScanning = true);

    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.camera);
      if (image == null) return;

      // Mock AI analysis - replace with actual ML Kit implementation
      await Future.delayed(const Duration(seconds: 2));

      final mockResults = {
        'name': 'Grilled Chicken Salad',
        'calories': 350.0,
        'protein': 35.0,
        'carbs': 15.0,
        'fats': 18.0,
      };

      if (mounted) {
        showDialog(
          context: context,
          builder: (_) => AIScanResultDialog(
            imagePath: image.path,
            aiResults: mockResults,
            onConfirm: (results) async {
              final meal = Meal(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                name: results['name'] as String,
                quantity: '1 serving',
                mealType: MealType.lunch, // Default to lunch, user can change
                calories: (results['calories'] as double).round(),
                protein: (results['protein'] as double).round(),
                carbs: (results['carbs'] as double).round(),
                fats: (results['fats'] as double).round(),
                date: DateTime.now(),
                createdAt: DateTime.now(),
              );

              await _addMeal(meal);
            },
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error scanning food: $e'),
            backgroundColor: const Color(0xFFFF6B35),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isAIScanning = false);
      }
    }
  }
}

class AddMealDialog extends StatefulWidget {
  final MealType? initialType;
  final Function(Meal) onMealAdded;

  const AddMealDialog({super.key, this.initialType, required this.onMealAdded});

  @override
  State<AddMealDialog> createState() => _AddMealDialogState();
}

class _AddMealDialogState extends State<AddMealDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatsController = TextEditingController();

  MealType _selectedType = MealType.breakfast;

  @override
  void initState() {
    super.initState();
    if (widget.initialType != null) {
      _selectedType = widget.initialType!;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF1A1A2E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 400),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add Meal',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),

              // Meal Type Dropdown
              Text(
                'Meal Type',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A3E),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonFormField<MealType>(
                  initialValue: _selectedType,
                  dropdownColor: const Color(0xFF2A2A3E),
                  style: GoogleFonts.poppins(color: Colors.white),
                  decoration: const InputDecoration(border: InputBorder.none),
                  items: MealType.values.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(type.displayName),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedType = value);
                    }
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Food Name
              TextFormField(
                controller: _nameController,
                style: GoogleFonts.poppins(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Food Name',
                  labelStyle: GoogleFonts.poppins(color: Colors.white70),
                  filled: true,
                  fillColor: const Color(0xFF2A2A3E),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Please enter a food name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Nutritional Info Row
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _caloriesController,
                      style: GoogleFonts.poppins(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Calories',
                        labelStyle: GoogleFonts.poppins(color: Colors.white70),
                        filled: true,
                        fillColor: const Color(0xFF2A2A3E),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Required';
                        }
                        final num = double.tryParse(value!);
                        if (num == null || num < 0) {
                          return 'Invalid';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _proteinController,
                      style: GoogleFonts.poppins(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Protein (g)',
                        labelStyle: GoogleFonts.poppins(color: Colors.white70),
                        filled: true,
                        fillColor: const Color(0xFF2A2A3E),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Required';
                        }
                        final num = double.tryParse(value!);
                        if (num == null || num < 0) {
                          return 'Invalid';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _carbsController,
                      style: GoogleFonts.poppins(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Carbs (g)',
                        labelStyle: GoogleFonts.poppins(color: Colors.white70),
                        filled: true,
                        fillColor: const Color(0xFF2A2A3E),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Required';
                        }
                        final num = double.tryParse(value!);
                        if (num == null || num < 0) {
                          return 'Invalid';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _fatsController,
                      style: GoogleFonts.poppins(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Fats (g)',
                        labelStyle: GoogleFonts.poppins(color: Colors.white70),
                        filled: true,
                        fillColor: const Color(0xFF2A2A3E),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Required';
                        }
                        final num = double.tryParse(value!);
                        if (num == null || num < 0) {
                          return 'Invalid';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.poppins(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _submitMeal,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00D4FF),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Add Meal',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitMeal() {
    if (_formKey.currentState?.validate() ?? false) {
      final meal = Meal(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        quantity: '1 serving',
        mealType: _selectedType,
        calories: int.parse(_caloriesController.text),
        protein: int.parse(_proteinController.text),
        carbs: int.parse(_carbsController.text),
        fats: int.parse(_fatsController.text),
        date: DateTime.now(),
        createdAt: DateTime.now(),
      );

      widget.onMealAdded(meal);
      Navigator.pop(context);
    }
  }
}

class AIScanResultDialog extends StatefulWidget {
  final String imagePath;
  final Map<String, dynamic> aiResults;
  final Function(Map<String, dynamic>) onConfirm;

  const AIScanResultDialog({
    super.key,
    required this.imagePath,
    required this.aiResults,
    required this.onConfirm,
  });

  @override
  State<AIScanResultDialog> createState() => _AIScanResultDialogState();
}

class _AIScanResultDialogState extends State<AIScanResultDialog> {
  late Map<String, dynamic> _editableResults;

  @override
  void initState() {
    super.initState();
    _editableResults = Map.from(widget.aiResults);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF1A1A2E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AI Food Analysis',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),

            // Food Image Preview
            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                image: DecorationImage(
                  image: FileImage(File(widget.imagePath)),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Detected Food Name
            Text(
              'Detected: ${_editableResults['name']}',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),

            // Nutritional Information
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A3E),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _buildNutrientRow(
                    'Calories',
                    '${_editableResults['calories']} cal',
                  ),
                  const SizedBox(height: 8),
                  _buildNutrientRow(
                    'Protein',
                    '${_editableResults['protein']}g',
                  ),
                  const SizedBox(height: 8),
                  _buildNutrientRow('Carbs', '${_editableResults['carbs']}g'),
                  const SizedBox(height: 8),
                  _buildNutrientRow('Fats', '${_editableResults['fats']}g'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Text(
              'You can edit the detected information if needed',
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.white54),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: GoogleFonts.poppins(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      widget.onConfirm(_editableResults);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00FF88),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Add to Meals',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNutrientRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
