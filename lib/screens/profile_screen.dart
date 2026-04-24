import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';
import '../providers/progress_provider.dart';
import '../theme/app_theme.dart';
import '../services/firebase_auth_service.dart';

/// Profile / Settings screen where users can update their weight and height
/// at any time, view summary stats, and manage app data.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late TextEditingController _weightCtrl;
  late TextEditingController _heightCtrl;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<UserProvider>();
    _weightCtrl = TextEditingController(text: user.weightKg.toStringAsFixed(1));
    _heightCtrl = TextEditingController(text: user.heightCm.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final w = double.tryParse(_weightCtrl.text);
    final h = double.tryParse(_heightCtrl.text);
    if (w == null || h == null || w <= 0 || h <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid weight and height.')),
      );
      return;
    }
    await context.read<UserProvider>().saveProfile(w, h);
    setState(() => _saved = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _saved = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: Consumer2<UserProvider, ProgressProvider>(
        builder: (_, user, progress, __) {
          final totalMins = progress.totalSeconds ~/ 60;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Avatar & greeting ─────────────────────────────
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [AppTheme.primary, AppTheme.accent],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primary.withOpacity(0.3),
                              blurRadius: 20,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.person,
                            size: 44, color: Colors.white),
                      ),
                      const SizedBox(height: 12),
                      Text('Fitness Enthusiast',
                          style: GoogleFonts.inter(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      const SizedBox(height: 4),
                      Text(
                          '${user.weightKg.toStringAsFixed(0)} kg · ${user.heightCm.toStringAsFixed(0)} cm',
                          style: GoogleFonts.inter(
                              fontSize: 13, color: Colors.white54)),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // ── Stats row ─────────────────────────────────────
                Row(children: [
                  _MiniStat(
                      label: 'Workouts',
                      value: '${progress.logs.length}',
                      icon: Icons.fitness_center,
                      color: AppTheme.primary),
                  const SizedBox(width: 10),
                  _MiniStat(
                      label: 'Calories',
                      value: progress.totalCalories.toStringAsFixed(0),
                      icon: Icons.bolt,
                      color: AppTheme.success),
                  const SizedBox(width: 10),
                  _MiniStat(
                      label: 'Minutes',
                      value: '$totalMins',
                      icon: Icons.timer,
                      color: AppTheme.accent),
                  const SizedBox(width: 10),
                  _MiniStat(
                      label: 'Streak',
                      value: '${progress.streak}',
                      icon: Icons.local_fire_department,
                      color: AppTheme.warning),
                ]),

                const SizedBox(height: 32),

                // ── Edit profile ──────────────────────────────────
                Text('Edit Profile',
                    style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.bgCard,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: _weightCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Weight (kg)',
                          prefixIcon: Icon(Icons.monitor_weight_outlined,
                              color: AppTheme.primary, size: 20),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _heightCtrl,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Height (cm)',
                          prefixIcon: Icon(Icons.height,
                              color: AppTheme.primary, size: 20),
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _save,
                          icon: Icon(
                            _saved ? Icons.check_circle : Icons.save_outlined,
                            size: 18,
                          ),
                          label: Text(_saved ? 'Saved!' : 'Save Profile'),
                          style: _saved
                              ? ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.success)
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // ── App info ──────────────────────────────────────
                Text('App Info',
                    style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.bgCard,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      _InfoRow(label: 'App', value: 'FitPulse'),
                      _InfoRow(label: 'Version', value: '1.0.0'),
                      _InfoRow(label: 'Storage', value: 'Hive (offline)'),
                      _InfoRow(
                          label: 'Total Logs',
                          value: '${progress.logs.length} entries'),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // ── Account ───────────────────────────────────────
                Text('Account',
                    style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      try {
                        await FirebaseAuthService().signOut();
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Logout failed: $e')),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.logout, size: 18),
                    label: const Text('Log Out'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;

  const _MiniStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 6),
            Text(value,
                style: GoogleFonts.inter(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            Text(label,
                style: GoogleFonts.inter(fontSize: 9, color: Colors.white38)),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: GoogleFonts.inter(fontSize: 13, color: Colors.white54)),
          Text(value,
              style: GoogleFonts.inter(
                  fontSize: 13,
                  color: Colors.white,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
