import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/entities/diet_plan_entity.dart';
import '../../domain/entities/meal_entity.dart';
import '../../data/repositories/user_profile_repository_impl.dart';
import '../../data/repositories/nutrition_repository_impl.dart';
import '../../data/services/diet_planning_service.dart';
import 'user_profile_setup_screen.dart';

class DietChatbotScreen extends StatefulWidget {
  const DietChatbotScreen({super.key});

  @override
  State<DietChatbotScreen> createState() => _DietChatbotScreenState();
}

class _DietChatbotScreenState extends State<DietChatbotScreen> {
  final _userProfileRepo = UserProfileRepositoryImpl();
  final _nutritionRepo = NutritionRepositoryImpl();
  final _dietService = DietPlanningService();
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  UserProfile? _userProfile;
  DietPlan? _currentDietPlan;
  List<ChatMessage> _chatHistory = [];
  bool _isTyping = false;
  int _currentQuestionIndex = 0;

  final List<Map<String, dynamic>> _onboardingQuestions = [
    {
      'question': 'What is your primary fitness goal?',
      'options': ['Weight Loss', 'Weight Gain', 'Maintenance'],
      'field': 'goal',
    },
    {
      'question': 'How many days per week do you workout?',
      'options': ['0', '1-2', '3-4', '5-6', '7'],
      'field': 'workout_days',
    },
    {
      'question': 'What is your activity level outside of workouts?',
      'options': [
        'Sedentary',
        'Lightly Active',
        'Moderately Active',
        'Very Active',
        'Extremely Active',
      ],
      'field': 'activity_level',
    },
    {
      'question': 'Do you have any dietary preferences?',
      'options': [
        'Vegetarian',
        'Non-Vegetarian',
        'Vegan',
        'Keto',
        'Low Carb',
        'No Preference',
      ],
      'field': 'diet_preference',
    },
  ];

  final Map<String, dynamic> _userResponses = {};

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  Future<void> _initializeChat() async {
    setState(() => _isTyping = true);

    // Load user profile
    _userProfile = await _userProfileRepo.getUserProfile('current_user');

    // Load chat history
    _chatHistory = await _nutritionRepo.getChatHistory('current_user');

    // Load current diet plan
    _currentDietPlan = await _nutritionRepo.getCurrentDietPlan('current_user');

    if (_chatHistory.isEmpty) {
      // Start with welcome message
      await _addBotMessage(
        '👋 Hi! I\'m your AI Diet Assistant. I\'ll help you create a personalized diet plan. Let\'s start with a few questions to understand your goals and lifestyle.',
        'greeting',
      );

      if (_userProfile == null) {
        await _addBotMessage(
          'First, I need some basic information about you. Let\'s set up your profile.',
          'setup_prompt',
        );
        await _addBotMessage(
          'Would you like to set up your profile now?',
          'question',
        );
      } else {
        _startOnboarding();
      }
    } else {
      // Continue from where we left off
      _restoreChatState();
    }

    setState(() => _isTyping = false);
  }

  void _startOnboarding() {
    if (_currentQuestionIndex < _onboardingQuestions.length) {
      final question = _onboardingQuestions[_currentQuestionIndex];
      _addBotMessage(question['question'], 'question');
    }
  }

  void _restoreChatState() {
    // Find the last question asked
    for (int i = _chatHistory.length - 1; i >= 0; i--) {
      final message = _chatHistory[i];
      if (message.type == 'question' && !message.isUser) {
        // Find which question this was
        for (int j = 0; j < _onboardingQuestions.length; j++) {
          if (_onboardingQuestions[j]['question'] == message.content) {
            _currentQuestionIndex = j;
            break;
          }
        }
        break;
      }
    }
  }

  Future<void> _addBotMessage(String content, String type) async {
    final message = ChatMessage(
      id: 'bot_${DateTime.now().millisecondsSinceEpoch}',
      content: content,
      isUser: false,
      timestamp: DateTime.now(),
      type: type,
    );

    setState(() {
      _chatHistory.add(message);
    });

    await _nutritionRepo.addChatMessage(message);
    _scrollToBottom();
  }

  Future<void> _addUserMessage(String content) async {
    final message = ChatMessage(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      content: content,
      isUser: true,
      timestamp: DateTime.now(),
    );

    setState(() {
      _chatHistory.add(message);
    });

    await _nutritionRepo.addChatMessage(message);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleUserResponse(String response) async {
    await _addUserMessage(response);

    setState(() => _isTyping = true);

    if (_userProfile == null) {
      if (response.toLowerCase().contains('yes') ||
          response.toLowerCase().contains('sure')) {
        // Navigate to profile setup
        if (mounted) {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const UserProfileSetupScreen(),
            ),
          );

          if (result != null && mounted) {
            _userProfile = result as UserProfile;
            await _addBotMessage(
              'Great! Your profile is set up. Now let\'s create your personalized diet plan.',
              'confirmation',
            );
            _startOnboarding();
          }
        }
      } else {
        await _addBotMessage(
          'No problem! You can set up your profile later from the settings. For now, let\'s continue with some general questions.',
          'response',
        );
        _startOnboarding();
      }
    } else {
      // Handle onboarding responses
      if (_currentQuestionIndex < _onboardingQuestions.length) {
        final question = _onboardingQuestions[_currentQuestionIndex];
        _userResponses[question['field']] = response;

        _currentQuestionIndex++;

        if (_currentQuestionIndex < _onboardingQuestions.length) {
          final nextQuestion = _onboardingQuestions[_currentQuestionIndex];
          await _addBotMessage(nextQuestion['question'], 'question');
        } else {
          // All questions answered, generate diet plan
          await _generateDietPlan();
        }
      } else {
        // Handle general conversation
        await _handleGeneralQuery(response);
      }
    }

    setState(() => _isTyping = false);
  }

  Future<void> _generateDietPlan() async {
    await _addBotMessage(
      'Perfect! Based on your responses, I\'m creating your personalized diet plan...',
      'processing',
    );

    // Update user profile with responses
    if (_userProfile != null) {
      final updatedProfile = _userProfile!.copyWith(
        goal:
            _userResponses['goal']?.toLowerCase().replaceAll(' ', '_') ??
            _userProfile!.goal,
        workoutDaysPerWeek: _parseWorkoutDays(
          _userResponses['workout_days'] ?? '3-4',
        ),
        activityLevel:
            _userResponses['activity_level']?.toLowerCase().replaceAll(
              ' ',
              '_',
            ) ??
            _userProfile!.activityLevel,
        dietPreference:
            _userResponses['diet_preference']?.toLowerCase().replaceAll(
              ' ',
              '_',
            ) ??
            _userProfile!.dietPreference,
        updatedAt: DateTime.now(),
      );

      await _userProfileRepo.updateUserProfile(updatedProfile);
      _userProfile = updatedProfile;

      // Generate diet plan
      _currentDietPlan = _dietService.generateDietPlan(updatedProfile);
      await _nutritionRepo.saveDietPlan(_currentDietPlan!);

      // Present the diet plan
      await _presentDietPlan();
    }
  }

  Future<void> _presentDietPlan() async {
    if (_currentDietPlan == null) return;

    final plan = _currentDietPlan!;

    await _addBotMessage(
      '🎯 **Your Personalized Diet Plan**\n\n'
          '**Daily Targets:**\n'
          '• Calories: ${plan.dailyCalories} kcal\n'
          '• Protein: ${plan.dailyProtein.round()}g\n'
          '• Carbs: ${plan.dailyCarbs.round()}g\n'
          '• Fats: ${plan.dailyFats.round()}g\n\n'
          '**Goal:** ${plan.goal.displayName}',
      'plan_summary',
    );

    // Show meal suggestions
    await _addBotMessage(
      '**Meal Suggestions:**\n\n'
          '**Breakfast Options:**\n'
          '${plan.mealSuggestions[MealType.breakfast]?.map((meal) => '• ${meal.name} (${meal.calories} cal)').join('\n') ?? 'No suggestions available'}\n\n'
          '**Lunch Options:**\n'
          '${plan.mealSuggestions[MealType.lunch]?.map((meal) => '• ${meal.name} (${meal.calories} cal)').join('\n') ?? 'No suggestions available'}\n\n'
          '**Snack Options:**\n'
          '${plan.mealSuggestions[MealType.snack]?.map((meal) => '• ${meal.name} (${meal.calories} cal)').join('\n') ?? 'No suggestions available'}\n\n'
          '**Dinner Options:**\n'
          '${plan.mealSuggestions[MealType.dinner]?.map((meal) => '• ${meal.name} (${meal.calories} cal)').join('\n') ?? 'No suggestions available'}',
      'meal_suggestions',
    );

    // Show tips
    await _addBotMessage(
      '**💡 Tips for Success:**\n\n${plan.generalTips.map((tip) => '• $tip').join('\n')}',
      'tips',
    );

    await _addBotMessage(
      'Your diet plan is ready! You can now start logging your meals in the nutrition tracker. Would you like me to help you with anything else?',
      'completion',
    );
  }

  Future<void> _handleGeneralQuery(String query) async {
    final lowerQuery = query.toLowerCase();

    if (lowerQuery.contains('change') && lowerQuery.contains('plan')) {
      await _addBotMessage(
        'I can help you modify your diet plan. What would you like to change?',
        'response',
      );
    } else if (lowerQuery.contains('progress') ||
        lowerQuery.contains('how am i doing')) {
      await _analyzeProgress();
    } else if (lowerQuery.contains('meal') &&
        lowerQuery.contains('suggestion')) {
      await _provideMealSuggestions();
    } else if (lowerQuery.contains('calorie') ||
        lowerQuery.contains('protein') ||
        lowerQuery.contains('carb') ||
        lowerQuery.contains('fat')) {
      await _explainMacros();
    } else {
      await _addBotMessage(
        'I\'m here to help with your diet and nutrition questions. You can ask me about:\n'
            '• Meal suggestions\n'
            '• Understanding macros\n'
            '• Progress tracking\n'
            '• Modifying your diet plan\n'
            '• Nutrition tips\n\n'
            'What would you like to know?',
        'help',
      );
    }
  }

  Future<void> _analyzeProgress() async {
    if (_userProfile == null || _currentDietPlan == null) {
      await _addBotMessage(
        'I need your profile and diet plan to analyze progress. Let\'s set those up first.',
        'response',
      );
      return;
    }

    final todaysMeals = await _nutritionRepo.getMealsForDate(DateTime.now());
    final analysis = _dietService.analyzeNutritionProgress(
      _userProfile!,
      todaysMeals,
    );

    String progressMessage = '**📊 Your Progress Today:**\n\n';

    progressMessage +=
        'Calories: ${(analysis['calorieProgress'] * 100).round()}% of target\n';
    progressMessage +=
        'Protein: ${(analysis['proteinProgress'] * 100).round()}% of target\n';
    progressMessage += 'Meals logged: ${analysis['mealsLogged']}\n\n';

    if (analysis['insights'].isNotEmpty) {
      progressMessage +=
          '**💡 Insights:**\n${analysis['insights'].map((insight) => '• $insight').join('\n')}';
    }

    await _addBotMessage(progressMessage, 'progress');
  }

  Future<void> _provideMealSuggestions() async {
    if (_currentDietPlan == null) {
      await _addBotMessage(
        'Let\'s create your diet plan first so I can give you personalized suggestions.',
        'response',
      );
      return;
    }

    final suggestions = _currentDietPlan!.mealSuggestions;
    final randomMealType = suggestions.keys.elementAt(
      DateTime.now().millisecondsSinceEpoch % suggestions.length,
    );
    final mealOptions = suggestions[randomMealType] ?? [];

    if (mealOptions.isNotEmpty) {
      final randomMeal =
          mealOptions[DateTime.now().millisecondsSinceEpoch %
              mealOptions.length];
      await _addBotMessage(
        '**🍽️ Meal Suggestion for ${randomMealType.displayName}:**\n\n'
            '**${randomMeal.name}**\n'
            '• Calories: ${randomMeal.calories}\n'
            '• Protein: ${randomMeal.protein}g • Carbs: ${randomMeal.carbs}g • Fats: ${randomMeal.fats}g\n'
            '• Quantity: ${randomMeal.quantity}\n\n'
            '${randomMeal.description}\n\n'
            '**Alternatives:** ${randomMeal.alternatives.join(', ')}',
        'suggestion',
      );
    }
  }

  Future<void> _explainMacros() async {
    await _addBotMessage(
      '**🥑 Understanding Macros:**\n\n'
          '**Protein:** Essential for muscle repair and growth. Aim for 1.6-2.2g per kg of body weight.\n\n'
          '**Carbohydrates:** Primary energy source. Should be 40-60% of your daily calories.\n\n'
          '**Fats:** Important for hormone production and nutrient absorption. Should be 20-30% of your daily calories.\n\n'
          '**Calorie Calculation:**\n'
          '• 1g Protein = 4 calories\n'
          '• 1g Carbs = 4 calories\n'
          '• 1g Fat = 9 calories\n\n'
          'Your targets are calculated based on your profile and goals.',
      'education',
    );
  }

  int _parseWorkoutDays(String response) {
    switch (response) {
      case '0':
        return 0;
      case '1-2':
        return 1;
      case '3-4':
        return 3;
      case '5-6':
        return 5;
      case '7':
        return 7;
      default:
        return 3;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'AI Diet Assistant',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF0A0A0A),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () async {
              await _nutritionRepo.clearChatHistory('current_user');
              setState(() {
                _chatHistory.clear();
                _currentQuestionIndex = 0;
                _userResponses.clear();
              });
              _initializeChat();
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0A0A0A), Color(0xFF1A1A2E)],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _chatHistory.length + (_isTyping ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _chatHistory.length && _isTyping) {
                    return _buildTypingIndicator();
                  }

                  final message = _chatHistory[index];
                  return _buildMessageBubble(message);
                },
              ),
            ),
            _buildMessageInput(),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.8,
        ),
        decoration: BoxDecoration(
          color: message.isUser
              ? const Color(0xFF00D4FF)
              : Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          message.content,
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'AI is typing',
              style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF00D4FF),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              style: GoogleFonts.poppins(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Ask me about your diet...',
                hintStyle: GoogleFonts.poppins(color: Colors.white54),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.1),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onSubmitted: (value) {
                if (value.trim().isNotEmpty) {
                  _handleUserResponse(value.trim());
                  _messageController.clear();
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          FloatingActionButton(
            onPressed: () {
              final message = _messageController.text.trim();
              if (message.isNotEmpty) {
                _handleUserResponse(message);
                _messageController.clear();
              }
            },
            backgroundColor: const Color(0xFF00D4FF),
            child: const Icon(Icons.send, color: Colors.white),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
