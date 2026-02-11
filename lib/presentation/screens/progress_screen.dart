import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../ml/step_counter_service.dart';
import '../../widgets/steps_analytics_widget.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final stepCounterService = context.read<StepCounterService>();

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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Text(
                  'Progress & Analytics',
                  style: GoogleFonts.poppins(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Track your fitness journey',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 32),

                // Steps Analytics Section
                _buildSectionTitle('Daily Activity'),
                const SizedBox(height: 16),
                StepsAnalyticsWidget(stepCounterService: stepCounterService),
                const SizedBox(height: 32),

                // Weight Tracking
                _buildSectionTitle('Weight Tracking'),
                const SizedBox(height: 16),
                _buildWeightChart(),
                const SizedBox(height: 32),

                // Strength Progress
                _buildSectionTitle('Strength Progress'),
                const SizedBox(height: 16),
                _buildStrengthProgress(),
                const SizedBox(height: 32),

                // Body Stats
                _buildSectionTitle('Body Statistics'),
                const SizedBox(height: 16),
                _buildBodyStats(),
              ],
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

  Widget _buildWeightChart() {
    final weightData = [75.5, 74.8, 74.2, 73.9, 73.5, 73.1, 72.8];
    final dates = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Card(
      child: Container(
        padding: const EdgeInsets.all(20),
        height: 250,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Weekly Weight',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00FF88).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '-2.7 kg',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: const Color(0xFF00FF88),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(7, (index) {
                  final maxWeight = weightData.reduce((a, b) => a > b ? a : b);
                  final minWeight = weightData.reduce((a, b) => a < b ? a : b);
                  final range = maxWeight - minWeight;
                  final height = range > 0
                      ? ((weightData[index] - minWeight) / range) * 80 + 10
                      : 60.0;

                  return Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        width: 30,
                        height: height,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              const Color(0xFF00D4FF).withValues(alpha: 0.8),
                              const Color(0xFF00FF88).withValues(alpha: 0.8),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        dates[index],
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: Colors.white70,
                        ),
                      ),
                      Text(
                        '${weightData[index]}',
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          color: Colors.white54,
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStrengthProgress() {
    final exercises = [
      {'name': 'Bench Press', 'progress': 0.85, 'weight': '80kg'},
      {'name': 'Squats', 'progress': 0.72, 'weight': '100kg'},
      {'name': 'Deadlifts', 'progress': 0.68, 'weight': '120kg'},
      {'name': 'Pull-ups', 'progress': 0.9, 'weight': 'Bodyweight'},
    ];

    return Column(
      children: exercises.map((exercise) {
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      exercise['name'] as String,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      exercise['weight'] as String,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: const Color(0xFF00FF88),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: exercise['progress'] as double,
                  backgroundColor: Colors.white.withValues(alpha: 0.1),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF00FF88),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${((exercise['progress'] as double) * 100).round()}% of goal',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildBodyStats() {
    final stats = [
      {
        'label': 'BMI',
        'value': '22.3',
        'unit': '',
        'status': 'Normal',
        'color': const Color(0xFF00FF88),
      },
      {
        'label': 'Body Fat',
        'value': '15.2',
        'unit': '%',
        'status': 'Good',
        'color': const Color(0xFF00FF88),
      },
      {
        'label': 'Muscle Mass',
        'value': '68.5',
        'unit': '%',
        'status': 'Excellent',
        'color': const Color(0xFF00D4FF),
      },
      {
        'label': 'Water Content',
        'value': '62.1',
        'unit': '%',
        'status': 'Optimal',
        'color': const Color(0xFF00D4FF),
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.2,
      ),
      itemCount: stats.length,
      itemBuilder: (context, index) {
        final stat = stats[index];
        return Card(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  (stat['color'] as Color).withValues(alpha: 0.1),
                  (stat['color'] as Color).withValues(alpha: 0.05),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  stat['label'] as String,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${stat['value']}${stat['unit']}',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  stat['status'] as String,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: stat['color'] as Color,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
