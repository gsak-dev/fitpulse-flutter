import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/progress_provider.dart';
import '../services/export_service.dart';
import '../theme/app_theme.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Consumer<ProgressProvider>(
        builder: (_, progress, __) {
          final totalMins = progress.totalSeconds ~/ 60;
          return CustomScrollView(
            slivers: [
              // ── Header ─────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Your Progress',
                              style: GoogleFonts.inter(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white)),
                          if (progress.logs.isNotEmpty)
                            GestureDetector(
                              onTap: () => ExportService.shareWorkoutHistory(context),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppTheme.bgCard,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.share_outlined,
                                    color: Colors.white54, size: 20),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('Keep the streak alive! 🔥',
                          style: GoogleFonts.inter(
                              fontSize: 14, color: Colors.white54)),
                    ],
                  ),
                ),
              ),

              // ── Stat cards row ─────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(children: [
                    _StatCard(
                      label: 'Streak',
                      value: '${progress.streak}',
                      unit: 'days',
                      icon: Icons.local_fire_department,
                      color: AppTheme.warning,
                    ),
                    const SizedBox(width: 12),
                    _StatCard(
                      label: 'Calories',
                      value: progress.totalCalories.toStringAsFixed(0),
                      unit: 'kcal',
                      icon: Icons.bolt,
                      color: AppTheme.success,
                    ),
                    const SizedBox(width: 12),
                    _StatCard(
                      label: 'Time',
                      value: '$totalMins',
                      unit: 'min',
                      icon: Icons.timer_outlined,
                      color: AppTheme.accent,
                    ),
                  ]),
                ),
              ),

              // ── Recent workouts ────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
                  child: Text('Recent Workouts',
                      style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white)),
                ),
              ),

              if (progress.logs.isEmpty)
                SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(children: [
                        const Icon(Icons.fitness_center,
                            size: 48, color: Colors.white12),
                        const SizedBox(height: 12),
                        Text('No workouts yet. Start one!',
                            style: GoogleFonts.inter(color: Colors.white38)),
                      ]),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        final log = progress.logs[i];
                        final mins = log.durationSeconds ~/ 60;
                        final secs = log.durationSeconds % 60;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.bgCard,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppTheme.primary.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.fitness_center,
                                  color: AppTheme.primary, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(log.exerciseName,
                                      style: GoogleFonts.inter(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14)),
                                  const SizedBox(height: 2),
                                  Text(
                                    DateFormat('d MMM yyyy').format(log.date),
                                    style: GoogleFonts.inter(
                                        color: Colors.white38, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${log.caloriesBurned.toStringAsFixed(1)} kcal',
                                  style: GoogleFonts.inter(
                                      color: AppTheme.success,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13),
                                ),
                                Text(
                                  '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}',
                                  style: GoogleFonts.inter(
                                      color: Colors.white38, fontSize: 12),
                                ),
                              ],
                            ),
                          ]),
                        );
                      },
                      childCount: progress.logs.length,
                    ),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(value,
                style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            Text('$label ($unit)',
                style: GoogleFonts.inter(fontSize: 10, color: Colors.white38)),
          ],
        ),
      ),
    );
  }
}
