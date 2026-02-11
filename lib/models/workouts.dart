import 'package:flutter/material.dart';

class WorkoutCategory {
  final String name;
  final String difficulty;
  final int duration;
  final int calories;
  final IconData icon;
  final List<Color> gradient;
  final List<Exercise> exercises;

  const WorkoutCategory({
    required this.name,
    required this.difficulty,
    required this.duration,
    required this.calories,
    required this.icon,
    required this.gradient,
    required this.exercises,
  });
}

class Exercise {
  final String name;
  final String description;
  final int sets;
  final int reps;
  final int restTime; // in seconds
  final String imageUrl;
  final String targetMuscles;

  const Exercise({
    required this.name,
    required this.description,
    required this.sets,
    required this.reps,
    required this.restTime,
    required this.imageUrl,
    required this.targetMuscles,
  });
}

// Sample workout categories with exercises
const workoutCategories = [
  WorkoutCategory(
    name: 'Chest',
    difficulty: 'Intermediate',
    duration: 45,
    calories: 320,
    icon: Icons.favorite,
    gradient: [Color(0xFFFF6B35), Color(0xFFCC5500)],
    exercises: chestExercises,
  ),
  WorkoutCategory(
    name: 'Back',
    difficulty: 'Advanced',
    duration: 50,
    calories: 380,
    icon: Icons.accessibility,
    gradient: [Color(0xFF00FF88), Color(0xFF00CC66)],
    exercises: backExercises,
  ),
  WorkoutCategory(
    name: 'Legs',
    difficulty: 'Beginner',
    duration: 40,
    calories: 290,
    icon: Icons.directions_walk,
    gradient: [Color(0xFF00D4FF), Color(0xFF0099CC)],
    exercises: legExercises,
  ),
  WorkoutCategory(
    name: 'Arms',
    difficulty: 'Intermediate',
    duration: 35,
    calories: 250,
    icon: Icons.fitness_center,
    gradient: [Color(0xFFFF6B35), Color(0xFFFF4444)],
    exercises: armExercises,
  ),
  WorkoutCategory(
    name: 'Cardio',
    difficulty: 'Beginner',
    duration: 30,
    calories: 280,
    icon: Icons.directions_run,
    gradient: [Color(0xFF00FF88), Color(0xFF00FF44)],
    exercises: cardioExercises,
  ),
  WorkoutCategory(
    name: 'Core',
    difficulty: 'Advanced',
    duration: 25,
    calories: 200,
    icon: Icons.circle,
    gradient: [Color(0xFF00D4FF), Color(0xFF00FF88)],
    exercises: coreExercises,
  ),
];

const chestExercises = [
  Exercise(
    name: 'Push-ups',
    description:
        'Classic bodyweight exercise targeting chest, shoulders, and triceps',
    sets: 3,
    reps: 12,
    restTime: 60,
    imageUrl: 'assets/images/pushups.png',
    targetMuscles: 'Chest, Shoulders, Triceps',
  ),
  Exercise(
    name: 'Bench Press',
    description: 'Compound movement for chest development',
    sets: 4,
    reps: 8,
    restTime: 90,
    imageUrl: 'assets/images/bench_press.png',
    targetMuscles: 'Chest, Triceps, Shoulders',
  ),
  Exercise(
    name: 'Chest Flyes',
    description: 'Isolation exercise for chest muscles',
    sets: 3,
    reps: 10,
    restTime: 60,
    imageUrl: 'assets/images/chest_flyes.png',
    targetMuscles: 'Chest',
  ),
];

const backExercises = [
  Exercise(
    name: 'Pull-ups',
    description: 'Bodyweight back exercise targeting lats and biceps',
    sets: 3,
    reps: 8,
    restTime: 90,
    imageUrl: 'assets/images/pullups.png',
    targetMuscles: 'Lats, Biceps, Rhomboids',
  ),
  Exercise(
    name: 'Deadlifts',
    description: 'Compound movement for overall back strength',
    sets: 4,
    reps: 6,
    restTime: 120,
    imageUrl: 'assets/images/deadlifts.png',
    targetMuscles: 'Erector Spinae, Glutes, Hamstrings',
  ),
  Exercise(
    name: 'Rows',
    description: 'Horizontal pulling movement for mid-back',
    sets: 3,
    reps: 10,
    restTime: 60,
    imageUrl: 'assets/images/rows.png',
    targetMuscles: 'Rhomboids, Middle Trapezius',
  ),
];

const legExercises = [
  Exercise(
    name: 'Squats',
    description: 'Fundamental lower body exercise',
    sets: 4,
    reps: 10,
    restTime: 90,
    imageUrl: 'assets/images/squats.png',
    targetMuscles: 'Quads, Glutes, Hamstrings',
  ),
  Exercise(
    name: 'Lunges',
    description: 'Unilateral leg exercise for balance and strength',
    sets: 3,
    reps: 12,
    restTime: 60,
    imageUrl: 'assets/images/lunges.png',
    targetMuscles: 'Quads, Glutes, Hamstrings',
  ),
  Exercise(
    name: 'Calf Raises',
    description: 'Isolation exercise for calf muscles',
    sets: 3,
    reps: 15,
    restTime: 45,
    imageUrl: 'assets/images/calf_raises.png',
    targetMuscles: 'Calves',
  ),
];

const armExercises = [
  Exercise(
    name: 'Bicep Curls',
    description: 'Isolation exercise for biceps',
    sets: 3,
    reps: 12,
    restTime: 60,
    imageUrl: 'assets/images/bicep_curls.png',
    targetMuscles: 'Biceps',
  ),
  Exercise(
    name: 'Tricep Dips',
    description: 'Bodyweight exercise for triceps',
    sets: 3,
    reps: 10,
    restTime: 60,
    imageUrl: 'assets/images/tricep_dips.png',
    targetMuscles: 'Triceps',
  ),
  Exercise(
    name: 'Shoulder Press',
    description: 'Compound movement for shoulders',
    sets: 4,
    reps: 8,
    restTime: 90,
    imageUrl: 'assets/images/shoulder_press.png',
    targetMuscles: 'Shoulders, Triceps',
  ),
];

const cardioExercises = [
  Exercise(
    name: 'Burpees',
    description: 'Full body cardio exercise',
    sets: 3,
    reps: 10,
    restTime: 60,
    imageUrl: 'assets/images/burpees.png',
    targetMuscles: 'Full Body',
  ),
  Exercise(
    name: 'Mountain Climbers',
    description: 'Dynamic core and cardio exercise',
    sets: 3,
    reps: 20,
    restTime: 45,
    imageUrl: 'assets/images/mountain_climbers.png',
    targetMuscles: 'Core, Shoulders',
  ),
  Exercise(
    name: 'Jumping Jacks',
    description: 'Classic cardio warm-up exercise',
    sets: 3,
    reps: 30,
    restTime: 30,
    imageUrl: 'assets/images/jumping_jacks.png',
    targetMuscles: 'Full Body',
  ),
];

const coreExercises = [
  Exercise(
    name: 'Planks',
    description: 'Isometric core exercise',
    sets: 3,
    reps: 1, // time-based
    restTime: 60,
    imageUrl: 'assets/images/planks.png',
    targetMuscles: 'Core, Shoulders',
  ),
  Exercise(
    name: 'Russian Twists',
    description: 'Rotational core exercise',
    sets: 3,
    reps: 20,
    restTime: 45,
    imageUrl: 'assets/images/russian_twists.png',
    targetMuscles: 'Obliques, Core',
  ),
  Exercise(
    name: 'Leg Raises',
    description: 'Lower abs focused exercise',
    sets: 3,
    reps: 12,
    restTime: 60,
    imageUrl: 'assets/images/leg_raises.png',
    targetMuscles: 'Lower Abs, Hip Flexors',
  ),
];
