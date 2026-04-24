import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

/// Draws a circular arc countdown timer using CustomPainter.
/// Receives [totalSeconds] and [remainingSeconds] from [WorkoutProvider]
/// and repaints whenever the provider notifies (every second).
class CircularCountdownTimer extends StatelessWidget {
  final int totalSeconds;
  final int remainingSeconds;
  final Color color;
  final double size;

  const CircularCountdownTimer({
    super.key,
    required this.totalSeconds,
    required this.remainingSeconds,
    required this.color,
    this.size = 200,
  });

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final progress = totalSeconds == 0 ? 1.0 : remainingSeconds / totalSeconds;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ArcPainter(
          progress: progress,
          ringColor: color,
          bgColor: AppTheme.bgSurface,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _formatTime(remainingSeconds),
                style: GoogleFonts.inter(
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                '/ ${_formatTime(totalSeconds)}',
                style: GoogleFonts.inter(
                    fontSize: 13, color: Colors.white38),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  final double progress; // 1.0 = full, 0.0 = empty
  final Color ringColor;
  final Color bgColor;

  const _ArcPainter({
    required this.progress,
    required this.ringColor,
    required this.bgColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;
    const strokeWidth = 12.0;

    // Background ring
    final bgPaint = Paint()
      ..color = bgColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc — sweeps clockwise from top (-π/2)
    if (progress > 0) {
      final progressPaint = Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,           // start at 12 o'clock
        2 * pi * progress, // sweep proportional to remaining time
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.progress != progress || old.ringColor != ringColor;
}
