import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/bmi_record.dart';
import '../theme/app_theme.dart';

/// Line chart showing BMI measurements over time.
class BMIHistoryChart extends StatelessWidget {
  final List<BMIRecord> records;
  const BMIHistoryChart({super.key, required this.records});

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return Center(
        child: Text('No BMI records yet.',
            style: GoogleFonts.inter(color: Colors.white30, fontSize: 13)),
      );
    }

    // Show up to 10 most recent records, in chronological order
    final shown = records.reversed.take(10).toList();
    final spots = shown
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.bmi))
        .toList();

    final allBmi = shown.map((r) => r.bmi).toList();
    final minBmi = allBmi.reduce((a, b) => a < b ? a : b);
    final maxBmi = allBmi.reduce((a, b) => a > b ? a : b);

    return LineChart(
      LineChartData(
        minY: (minBmi - 2).clamp(10, 40),
        maxY: (maxBmi + 2).clamp(10, 50),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.3,
            color: AppTheme.primary,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, _, __, ___) => FlDotCirclePainter(
                radius: 5,
                color: AppTheme.primary,
                strokeWidth: 2,
                strokeColor: AppTheme.bgDark,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  AppTheme.primary.withOpacity(0.25),
                  AppTheme.primary.withOpacity(0.0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
        // BMI reference lines
        extraLinesData: ExtraLinesData(horizontalLines: [
          HorizontalLine(y: 18.5, color: AppTheme.accent.withOpacity(0.5),
              strokeWidth: 1, dashArray: [4, 4]),
          HorizontalLine(y: 25.0, color: AppTheme.warning.withOpacity(0.5),
              strokeWidth: 1, dashArray: [4, 4]),
          HorizontalLine(y: 30.0, color: AppTheme.error.withOpacity(0.5),
              strokeWidth: 1, dashArray: [4, 4]),
        ]),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              getTitlesWidget: (v, _) => Text(
                v.toStringAsFixed(0),
                style: GoogleFonts.inter(fontSize: 9, color: Colors.white30),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, meta) {
                final idx = v.toInt();
                if (idx >= shown.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    DateFormat('d/M').format(shown[idx].date),
                    style: GoogleFonts.inter(fontSize: 9, color: Colors.white38),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          show: true,
          getDrawingHorizontalLine: (_) =>
              const FlLine(color: Colors.white10, strokeWidth: 1),
          drawVerticalLine: false,
        ),
      ),
    );
  }
}
