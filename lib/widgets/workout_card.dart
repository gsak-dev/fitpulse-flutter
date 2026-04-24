import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/exercise.dart';
import '../theme/app_theme.dart';

class WorkoutCard extends StatelessWidget {
  final Exercise exercise;
  final List<Color> gradient;
  final VoidCallback onTap;

  const WorkoutCard({
    super.key,
    required this.exercise,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Gradient icon box
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: LinearGradient(
                      colors: gradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Icon(Icons.fitness_center,
                      color: Colors.white, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(exercise.name,
                          style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.white)),
                      const SizedBox(height: 2),
                      Text(
                        exercise.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                            fontSize: 12, color: Colors.white38),
                      ),
                      const SizedBox(height: 6),
                      Row(children: [
                        const Icon(Icons.local_fire_department,
                            size: 12, color: AppTheme.warning),
                        const SizedBox(width: 3),
                        Text('MET ${exercise.metValue}',
                            style: GoogleFonts.inter(
                                fontSize: 11, color: Colors.white38)),
                        const SizedBox(width: 12),
                        const Icon(Icons.timer_outlined,
                            size: 12, color: AppTheme.accent),
                        const SizedBox(width: 3),
                        Text(
                          '${exercise.durationOptions.map((s) => '${s}s').join(' · ')}',
                          style: GoogleFonts.inter(
                              fontSize: 11, color: Colors.white38),
                        ),
                      ]),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.white24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
