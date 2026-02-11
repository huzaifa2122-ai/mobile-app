import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/repositories/user_profile_repository.dart';

class UserProfileSetupScreen extends StatefulWidget {
  const UserProfileSetupScreen({super.key});

  @override
  State<UserProfileSetupScreen> createState() => _UserProfileSetupScreenState();
}

class _UserProfileSetupScreenState extends State<UserProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  late final UserProfileRepository _repository;

  // Form controllers
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _targetWeightController = TextEditingController();

  String _selectedGender = 'male';
  String _selectedActivityLevel = 'moderately_active';
  String _selectedGoal = 'maintenance';
  String _selectedDietPreference = 'non_vegetarian';
  final List<String> _selectedAllergies = [];
  int _workoutDaysPerWeek = 3;

  final List<String> _genders = ['male', 'female', 'other'];
  final List<String> _activityLevels = [
    'sedentary',
    'lightly_active',
    'moderately_active',
    'very_active',
    'extremely_active',
  ];
  final List<String> _goals = ['weight_loss', 'weight_gain', 'maintenance'];
  final List<String> _dietPreferences = [
    'vegetarian',
    'non_vegetarian',
    'vegan',
    'keto',
    'low_carb',
  ];
  final List<String> _allergyOptions = [
    'nuts',
    'dairy',
    'eggs',
    'gluten',
    'soy',
    'shellfish',
    'fish',
  ];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _repository = context.read<UserProfileRepository>();
    _loadExistingProfile();
  }

  Future<void> _loadExistingProfile() async {
    setState(() => _isLoading = true);
    try {
      final profile = await _repository.getUserProfile('current_user');
      if (profile != null) {
        _nameController.text = profile.name;
        _ageController.text = profile.age.toString();
        _heightController.text = profile.height.toString();
        _weightController.text = profile.weight.toString();
        _selectedGender = profile.gender;
        _selectedActivityLevel = profile.activityLevel;
        _selectedGoal = profile.goal;
        _selectedDietPreference = profile.dietPreference;
        _selectedAllergies.addAll(profile.allergies);
        _workoutDaysPerWeek = profile.workoutDaysPerWeek;
        if (profile.targetWeight != null) {
          _targetWeightController.text = profile.targetWeight.toString();
        }
      }
    } catch (e) {
      // Handle error
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Text(
                          'Set Up Your Profile',
                          style: GoogleFonts.poppins(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'This helps us create personalized diet plans for you',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Basic Information
                        _buildSectionTitle('Basic Information'),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _nameController,
                          label: 'Full Name',
                          validator: (value) => value?.isEmpty ?? true
                              ? 'Name is required'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _ageController,
                                label: 'Age',
                                keyboardType: TextInputType.number,
                                validator: (value) {
                                  final age = int.tryParse(value ?? '');
                                  if (age == null || age < 10 || age > 100) {
                                    return 'Enter valid age (10-100)';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildDropdownField(
                                label: 'Gender',
                                value: _selectedGender,
                                items: _genders,
                                onChanged: (value) =>
                                    setState(() => _selectedGender = value!),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),

                        // Physical Information
                        _buildSectionTitle('Physical Information'),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _heightController,
                                label: 'Height (cm)',
                                keyboardType: TextInputType.number,
                                validator: (value) {
                                  final height = double.tryParse(value ?? '');
                                  if (height == null ||
                                      height < 100 ||
                                      height > 250) {
                                    return 'Enter valid height (100-250 cm)';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildTextField(
                                controller: _weightController,
                                label: 'Weight (kg)',
                                keyboardType: TextInputType.number,
                                validator: (value) {
                                  final weight = double.tryParse(value ?? '');
                                  if (weight == null ||
                                      weight < 30 ||
                                      weight > 300) {
                                    return 'Enter valid weight (30-300 kg)';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _targetWeightController,
                          label: 'Target Weight (kg) - Optional',
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 32),

                        // Lifestyle Information
                        _buildSectionTitle('Lifestyle & Goals'),
                        const SizedBox(height: 16),
                        _buildDropdownField(
                          label: 'Activity Level',
                          value: _formatActivityLevel(_selectedActivityLevel),
                          items: _activityLevels
                              .map((level) => _formatActivityLevel(level))
                              .toList(),
                          onChanged: (value) => setState(
                            () => _selectedActivityLevel =
                                _activityLevels[_activityLevels.indexOf(
                                  value!.toLowerCase().replaceAll(' ', '_'),
                                )],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildDropdownField(
                          label: 'Primary Goal',
                          value: _formatGoal(_selectedGoal),
                          items: _goals
                              .map((goal) => _formatGoal(goal))
                              .toList(),
                          onChanged: (value) => setState(
                            () => _selectedGoal =
                                _goals[_goals.indexOf(
                                  value!.toLowerCase().replaceAll(' ', '_'),
                                )],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildDropdownField(
                          label: 'Diet Preference',
                          value: _formatDietPreference(_selectedDietPreference),
                          items: _dietPreferences
                              .map((pref) => _formatDietPreference(pref))
                              .toList(),
                          onChanged: (value) => setState(
                            () => _selectedDietPreference =
                                _dietPreferences[_dietPreferences.indexOf(
                                  value!.toLowerCase().replaceAll(' ', '_'),
                                )],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildSliderField(
                          label: 'Workout Days per Week',
                          value: _workoutDaysPerWeek.toDouble(),
                          min: 0,
                          max: 7,
                          divisions: 7,
                          onChanged: (value) => setState(
                            () => _workoutDaysPerWeek = value.toInt(),
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Allergies
                        _buildSectionTitle('Allergies (Optional)'),
                        const SizedBox(height: 16),
                        _buildAllergySelector(),
                        const SizedBox(height: 48),

                        // Save Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _saveProfile,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF00D4FF),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Save Profile',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: GoogleFonts.poppins(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: Colors.white70),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white30),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF00D4FF)),
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: Colors.white70),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white30),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF00D4FF)),
        ),
      ),
      dropdownColor: const Color(0xFF1A1A2E),
      style: GoogleFonts.poppins(color: Colors.white),
      items: items.map((item) {
        return DropdownMenuItem(
          value: item,
          child: Text(item, style: GoogleFonts.poppins(color: Colors.white)),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildSliderField({
    required String label,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required void Function(double) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label: ${value.toInt()}',
          style: GoogleFonts.poppins(fontSize: 16, color: Colors.white),
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          activeColor: const Color(0xFF00D4FF),
          inactiveColor: Colors.white30,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildAllergySelector() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _allergyOptions.map((allergy) {
        final isSelected = _selectedAllergies.contains(allergy);
        return FilterChip(
          label: Text(
            allergy,
            style: GoogleFonts.poppins(
              color: isSelected ? Colors.white : Colors.white70,
            ),
          ),
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              if (selected) {
                _selectedAllergies.add(allergy);
              } else {
                _selectedAllergies.remove(allergy);
              }
            });
          },
          backgroundColor: Colors.white.withValues(alpha: 0.1),
          selectedColor: const Color(0xFF00D4FF).withValues(alpha: 0.3),
          checkmarkColor: Colors.white,
        );
      }).toList(),
    );
  }

  String _formatActivityLevel(String level) {
    return level
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  String _formatGoal(String goal) {
    switch (goal) {
      case 'weight_loss':
        return 'Weight Loss';
      case 'weight_gain':
        return 'Weight Gain';
      case 'maintenance':
        return 'Maintenance';
      default:
        return goal;
    }
  }

  String _formatDietPreference(String preference) {
    switch (preference) {
      case 'non_vegetarian':
        return 'Non-Vegetarian';
      case 'low_carb':
        return 'Low Carb';
      default:
        return preference[0].toUpperCase() + preference.substring(1);
    }
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);

      try {
        final profile = UserProfile(
          id: 'current_user',
          name: _nameController.text,
          age: int.parse(_ageController.text),
          gender: _selectedGender,
          height: double.parse(_heightController.text),
          weight: double.parse(_weightController.text),
          activityLevel: _selectedActivityLevel,
          goal: _selectedGoal,
          dietPreference: _selectedDietPreference,
          allergies: _selectedAllergies,
          workoutDaysPerWeek: _workoutDaysPerWeek,
          targetWeight: _targetWeightController.text.isNotEmpty
              ? double.parse(_targetWeightController.text)
              : null,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        await _repository.saveUserProfile(profile);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile saved successfully!'),
              backgroundColor: Color(0xFF00FF88),
            ),
          );
          Navigator.pop(context, profile);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error saving profile: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _targetWeightController.dispose();
    super.dispose();
  }
}
