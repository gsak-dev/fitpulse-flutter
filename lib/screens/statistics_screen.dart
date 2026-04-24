import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/progress_provider.dart';
import '../providers/bmi_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/weekly_calories_chart.dart';
import '../widgets/workout_time_chart.dart';
import '../widgets/bmi_history_chart.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Statistics',
                style: GoogleFonts.inter(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 4),
            Text('Your weekly performance',
                style: GoogleFonts.inter(
                    fontSize: 14, color: Colors.white54)),
            const SizedBox(height: 28),

            // ── Weekly Calories Bar Chart ─────────────────────
            Consumer<ProgressProvider>(
              builder: (_, progress, __) => _ChartCard(
                title: 'Weekly Calories',
                subtitle: 'Calories burned per day (last 7 days)',
                icon: Icons.local_fire_department,
                iconColor: AppTheme.warning,
                child: SizedBox(
                  height: 180,
                  child: WeeklyCaloriesChart(data: progress.weeklyCalories),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Workout Time Line Chart ───────────────────────
            Consumer<ProgressProvider>(
              builder: (_, progress, __) => _ChartCard(
                title: 'Workout Time',
                subtitle: 'Minutes per day (last 7 days)',
                icon: Icons.timer_outlined,
                iconColor: AppTheme.accent,
                child: SizedBox(
                  height: 180,
                  child: WorkoutTimeChart(data: progress.weeklyMinutes),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── BMI History Line Chart ────────────────────────
            Consumer<BMIProvider>(
              builder: (_, bmiProvider, __) => _ChartCard(
                title: 'BMI History',
                subtitle: 'Your BMI trend over time',
                icon: Icons.monitor_weight_outlined,
                iconColor: AppTheme.primary,
                child: SizedBox(
                  height: 180,
                  child: BMIHistoryChart(records: bmiProvider.records),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Widget child;

  const _ChartCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white)),
              Text(subtitle,
                  style:
                      GoogleFonts.inter(fontSize: 11, color: Colors.white38)),
            ]),
          ]),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}
