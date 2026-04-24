import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';
import '../providers/bmi_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/bmi_result_card.dart';

class BMICalculatorScreen extends StatefulWidget {
  const BMICalculatorScreen({super.key});

  @override
  State<BMICalculatorScreen> createState() => _BMICalculatorScreenState();
}

class _BMICalculatorScreenState extends State<BMICalculatorScreen> {
  final _heightCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  double? _bmiResult;
  bool _calculating = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<UserProvider>();
    _heightCtrl.text = user.heightCm.toStringAsFixed(0);
    _weightCtrl.text = user.weightKg.toStringAsFixed(0);
  }

  @override
  void dispose() {
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  Future<void> _calculate() async {
    final h = double.tryParse(_heightCtrl.text);
    final w = double.tryParse(_weightCtrl.text);
    if (h == null || w == null || h <= 0 || w <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid values.')),
      );
      return;
    }
    setState(() => _calculating = true);
    final bmi = await context.read<BMIProvider>().calculateAndSave(w, h);
    // Also update the user profile with latest stats
    await context.read<UserProvider>().saveProfile(w, h);
    setState(() {
      _bmiResult = bmi;
      _calculating = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('BMI Calculator',
                style: GoogleFonts.inter(
                    fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 4),
            Text('Find your Body Mass Index',
                style: GoogleFonts.inter(fontSize: 14, color: Colors.white54)),
            const SizedBox(height: 28),

            // ── Input card ────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  // Height and weight icons at top
                  Row(children: [
                    _InputField(
                      controller: _heightCtrl,
                      label: 'Height',
                      unit: 'cm',
                      icon: Icons.height,
                    ),
                    const SizedBox(width: 12),
                    _InputField(
                      controller: _weightCtrl,
                      label: 'Weight',
                      unit: 'kg',
                      icon: Icons.monitor_weight_outlined,
                    ),
                  ]),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _calculating ? null : _calculate,
                      icon: _calculating
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.calculate_outlined),
                      label:
                          Text(_calculating ? 'Calculating…' : 'Calculate BMI'),
                    ),
                  ),
                ],
              ),
            ),

            // ── Formula hint ──────────────────────────────────
            const SizedBox(height: 12),
            Center(
              child: Text('Formula: weight(kg) / height(m)²',
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.white30)),
            ),

            // ── Result ────────────────────────────────────────
            if (_bmiResult != null) ...[
              const SizedBox(height: 24),
              BMIResultCard(bmi: _bmiResult!),
            ],

            // ── History ───────────────────────────────────────
            const SizedBox(height: 28),
            Consumer<BMIProvider>(
              builder: (_, bmiProvider, __) {
                if (bmiProvider.records.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('History',
                        style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
                    const SizedBox(height: 12),
                    ...bmiProvider.records.take(5).map((r) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppTheme.bgCard,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(children: [
                            Icon(Icons.circle,
                                size: 10,
                                color: _categoryColor(r.category)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(r.category,
                                  style: GoogleFonts.inter(
                                      color: Colors.white, fontSize: 14)),
                            ),
                            Text('${r.bmi.toStringAsFixed(1)} BMI',
                                style: GoogleFonts.inter(
                                    color: Colors.white70,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(width: 8),
                            Text(
                              '${r.date.day}/${r.date.month}',
                              style: GoogleFonts.inter(
                                  fontSize: 12, color: Colors.white38),
                            ),
                          ]),
                        )),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Color _categoryColor(String category) {
    switch (category) {
      case 'Underweight': return AppTheme.accent;
      case 'Normal':      return AppTheme.success;
      case 'Overweight':  return AppTheme.warning;
      default:            return AppTheme.error;
    }
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String unit;
  final IconData icon;

  const _InputField({
    required this.controller,
    required this.label,
    required this.unit,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: '$label ($unit)',
          prefixIcon: Icon(icon, color: AppTheme.primary, size: 20),
        ),
      ),
    );
  }
}
