import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class BMIResultCard extends StatelessWidget {
  final double bmi;
  const BMIResultCard({super.key, required this.bmi});

  String get _category {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25.0) return 'Normal';
    if (bmi < 30.0) return 'Overweight';
    return 'Obese';
  }

  Color get _color {
    if (bmi < 18.5) return AppTheme.accent;
    if (bmi < 25.0) return AppTheme.success;
    if (bmi < 30.0) return AppTheme.warning;
    return AppTheme.error;
  }

  String get _advice {
    if (bmi < 18.5) return 'Consider increasing caloric intake and strength training.';
    if (bmi < 25.0) return 'Great job! Maintain your current lifestyle.';
    if (bmi < 30.0) return 'Light cardio and a balanced diet can help.';
    return 'Consult a healthcare provider for a personalised plan.';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color.withOpacity(0.4), width: 1.5),
      ),
      child: Column(
        children: [
          Row(children: [
            Text(
              bmi.toStringAsFixed(1),
              style: GoogleFonts.inter(
                fontSize: 52,
                fontWeight: FontWeight.bold,
                color: _color,
              ),
            ),
            const SizedBox(width: 16),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_category,
                  style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
              const SizedBox(height: 4),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: _color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('BMI Index',
                    style:
                        GoogleFonts.inter(fontSize: 12, color: _color)),
              ),
            ]),
          ]),
          const SizedBox(height: 12),
          // Scale bar
          _BMIScaleBar(bmi: bmi),
          const SizedBox(height: 12),
          Text(_advice,
              style: GoogleFonts.inter(fontSize: 13, color: Colors.white60, height: 1.4)),
        ],
      ),
    );
  }
}

class _BMIScaleBar extends StatelessWidget {
  final double bmi;
  const _BMIScaleBar({required this.bmi});

  @override
  Widget build(BuildContext context) {
    // Clamp BMI between 10 and 40 for the scale display
    final clamped = bmi.clamp(10.0, 40.0);
    final fraction = (clamped - 10) / 30;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Container(
            height: 8,
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [
                Color(0xFF00D4FF), // Under
                Color(0xFF2ED573), // Normal
                Color(0xFFFFBE00), // Over
                Color(0xFFFF4757), // Obese
              ]),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Stack(
          children: [
            const SizedBox(height: 20, width: double.infinity),
            Positioned(
              left: (MediaQuery.of(context).size.width - 80) * fraction,
              child: Column(children: [
                Container(width: 2, height: 8, color: Colors.white54),
                Text(bmi.toStringAsFixed(1),
                    style:
                        const TextStyle(color: Colors.white54, fontSize: 10)),
              ]),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: ['<18.5', '18.5', '25', '30', '≥30']
              .map((t) => Text(t,
                  style: const TextStyle(
                      color: Colors.white24, fontSize: 9)))
              .toList(),
        ),
      ],
    );
  }
}
