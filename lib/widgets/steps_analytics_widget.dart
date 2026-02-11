import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../ml/step_counter_service.dart';

/// Widget for displaying step counter data and analytics
class StepsAnalyticsWidget extends StatefulWidget {
  final StepCounterService stepCounterService;

  const StepsAnalyticsWidget({required this.stepCounterService, super.key});

  @override
  State<StepsAnalyticsWidget> createState() => _StepsAnalyticsWidgetState();
}

class _StepsAnalyticsWidgetState extends State<StepsAnalyticsWidget> {
  Map<String, int> _weeklySteps = {};
  int _totalWeeklySteps = 0;
  bool _isLoadingWeekly = true;

  @override
  void initState() {
    super.initState();
    _loadWeeklyData();
  }

  Future<void> _loadWeeklyData() async {
    try {
      final weeklyData = await widget.stepCounterService.getWeeklySteps();
      int total = 0;
      weeklyData.forEach((_, steps) {
        total += steps;
      });

      if (mounted) {
        setState(() {
          _weeklySteps = weeklyData;
          _totalWeeklySteps = total;
          _isLoadingWeekly = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading weekly steps: $e');
      if (mounted) {
        setState(() => _isLoadingWeekly = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Daily Steps Display
          _buildDailyStepsCard(),
          const SizedBox(height: 24),

          // Weekly Stats
          _buildSectionTitle('Weekly Overview'),
          const SizedBox(height: 16),
          _buildWeeklyStepsChart(),
          const SizedBox(height: 24),

          // Statistics
          _buildSectionTitle('Statistics'),
          const SizedBox(height: 16),
          _buildStatisticsCards(),
        ],
      ),
    );
  }

  Widget _buildDailyStepsCard() {
    return StreamBuilder<int>(
      stream: widget.stepCounterService.dailyStepsStream,
      initialData: widget.stepCounterService.dailySteps,
      builder: (context, snapshot) {
        final steps = snapshot.data ?? 0;
        final goalSteps = 10000;
        final progress = (steps / goalSteps).clamp(0.0, 1.0);

        return Card(
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF00D4FF),
                  const Color(0xFF00D4FF).withValues(alpha: 0.7),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                // Circular Progress
                SizedBox(
                  height: 200,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Background circle
                      CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 12,
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                      // Center text
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            steps.toString(),
                            style: GoogleFonts.poppins(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Steps',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Goal info
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Daily Goal',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                        Text(
                          '$goalSteps steps',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Remaining',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                        Text(
                          '${(goalSteps - steps).clamp(0, goalSteps)} steps',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildWeeklyStepsChart() {
    if (_isLoadingWeekly) {
      return const Center(child: CircularProgressIndicator());
    }

    final maxSteps = _weeklySteps.values.isEmpty
        ? 10000
        : _weeklySteps.values.reduce((a, b) => a > b ? a : b);

    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Steps This Week',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            // Bar chart
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: _weeklySteps.entries.map((entry) {
                final stepsHeight = maxSteps > 0
                    ? (entry.value / maxSteps) * 150
                    : 0.0;

                return Column(
                  children: [
                    // Value
                    Text(
                      '${(entry.value / 1000).toStringAsFixed(1)}k',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Bar
                    Container(
                      width: 30,
                      height: stepsHeight.clamp(10.0, 150.0),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            const Color(0xFF00D4FF),
                            const Color(0xFF00FF88),
                          ],
                        ),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(8),
                          topRight: Radius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Day label
                    Text(
                      entry.key.substring(0, 3),
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsCards() {
    const avgSteps = 7500; // Example average
    final todaySteps = widget.stepCounterService.dailySteps;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total This Week',
                _formatNumber(_totalWeeklySteps),
                const Color(0xFF00D4FF),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                'Average Daily',
                _formatNumber(avgSteps),
                const Color(0xFF00FF88),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Today\'s Activity',
                todaySteps > 0 ? 'Active' : 'Inactive',
                const Color(0xFFFF6B35),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                'Goal Progress',
                '${((todaySteps / 10000) * 100).toStringAsFixed(0)}%',
                const Color(0xFF9D4EDD),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, color.withValues(alpha: 0.7)],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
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

  String _formatNumber(int number) {
    if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}k';
    }
    return number.toString();
  }
}
