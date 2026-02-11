import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/workouts.dart';
import 'camera_screen.dart';

class WorkoutDetailScreen extends StatelessWidget {
  final WorkoutCategory category;

  const WorkoutDetailScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: category.gradient,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            category.name,
                            style: GoogleFonts.poppins(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            '${category.duration} min • ${category.calories} calories',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Exercise List
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFF0A0A0A),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(24),
                    itemCount: _getExercisesForCategory(category.name).length,
                    itemBuilder: (context, index) {
                      final exercise = _getExercisesForCategory(
                        category.name,
                      )[index];
                      return _buildExerciseCard(exercise, index + 1);
                    },
                  ),
                ),
              ),

              // Start Workout Button
              Container(
                color: const Color(0xFF0A0A0A),
                padding: const EdgeInsets.all(24),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CameraScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: category.gradient[0],
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: Text(
                    'Start Workout',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExerciseCard(Exercise exercise, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Exercise Number
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: category.gradient[0].withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  '$index',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: category.gradient[0],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Exercise Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.name,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${exercise.sets} sets × ${exercise.reps} reps',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.timer, size: 16, color: Colors.white54),
                      const SizedBox(width: 4),
                      Text(
                        '${exercise.restTime}s rest',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.white54,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Exercise Icon
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: category.gradient[0].withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Icon(exercise.icon, color: category.gradient[0]),
            ),
          ],
        ),
      ),
    );
  }

  List<Exercise> _getExercisesForCategory(String categoryName) {
    switch (categoryName) {
      case 'Chest':
        return [
          Exercise('Push-ups', 3, 12, 60, Icons.fitness_center),
          Exercise('Bench Press', 4, 10, 90, Icons.sports_baseball),
          Exercise('Chest Flyes', 3, 15, 45, Icons.flight),
          Exercise('Incline Press', 3, 12, 75, Icons.trending_up),
        ];
      case 'Back':
        return [
          Exercise('Pull-ups', 3, 8, 90, Icons.height),
          Exercise('Deadlifts', 4, 6, 120, Icons.fitness_center),
          Exercise('Rows', 3, 12, 60, Icons.rowing),
          Exercise('Face Pulls', 3, 15, 45, Icons.face),
        ];
      case 'Legs':
        return [
          Exercise('Squats', 4, 12, 60, Icons.accessibility),
          Exercise('Lunges', 3, 10, 45, Icons.directions_walk),
          Exercise('Leg Press', 3, 15, 75, Icons.fitness_center),
          Exercise('Calf Raises', 3, 20, 30, Icons.height),
        ];
      case 'Arms':
        return [
          Exercise('Bicep Curls', 3, 12, 45, Icons.fitness_center),
          Exercise('Tricep Dips', 3, 10, 60, Icons.chair),
          Exercise('Shoulder Press', 3, 12, 75, Icons.sports_handball),
          Exercise('Hammer Curls', 3, 15, 45, Icons.gavel),
        ];
      case 'Cardio':
        return [
          Exercise('Jumping Jacks', 3, 30, 30, Icons.accessibility_new),
          Exercise('Burpees', 3, 10, 60, Icons.flight_takeoff),
          Exercise('Mountain Climbers', 3, 20, 45, Icons.terrain),
          Exercise('High Knees', 3, 30, 30, Icons.directions_run),
        ];
      case 'Core':
        return [
          Exercise('Planks', 3, 60, 45, Icons.view_stream),
          Exercise('Crunches', 3, 20, 30, Icons.circle),
          Exercise('Russian Twists', 3, 15, 45, Icons.rotate_right),
          Exercise('Leg Raises', 3, 12, 60, Icons.height),
        ];
      default:
        return [];
    }
  }
}

class Exercise {
  final String name;
  final int sets;
  final int reps;
  final int restTime; // in seconds
  final IconData icon;

  const Exercise(this.name, this.sets, this.reps, this.restTime, this.icon);
}
