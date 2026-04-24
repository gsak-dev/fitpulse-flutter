import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/workout_category.dart';
import '../providers/user_provider.dart';
import '../providers/progress_provider.dart';
import '../providers/bmi_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/category_card.dart';
import 'bmi_calculator_screen.dart';
import 'profile_screen.dart';
import 'progress_screen.dart';
import 'statistics_screen.dart';
import 'workout_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Check if user profile is set after first frame, and sync data
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final userProvider = context.read<UserProvider>();
      
      // Fetch from cloud first
      await userProvider.syncFromCloud();
      if (!mounted) return;
      await context.read<ProgressProvider>().syncFromCloud();
      if (!mounted) return;
      await context.read<BMIProvider>().syncFromCloud();

      // If still no profile, show dialog
      if (!userProvider.isProfileSet && mounted) {
        _showProfileSetupDialog();
      }
    });
  }

  void _showProfileSetupDialog() {
    final weightCtrl = TextEditingController(text: '70');
    final heightCtrl = TextEditingController(text: '170');

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        title: Text('Set Up Your Profile',
            style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('We need your stats to calculate calories burned.',
                style: TextStyle(color: Colors.white60)),
            const SizedBox(height: 16),
            TextField(
              controller: weightCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Weight (kg)'),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: heightCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Height (cm)'),
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              final w = double.tryParse(weightCtrl.text) ?? 70.0;
              final h = double.tryParse(heightCtrl.text) ?? 170.0;
              context.read<UserProvider>().saveProfile(w, h);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          _WorkoutCategoriesTab(),
          BMICalculatorScreen(),
          ProgressScreen(),
          StatisticsScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded), label: 'Workouts'),
          BottomNavigationBarItem(icon: Icon(Icons.monitor_weight_outlined), label: 'BMI'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart_rounded), label: 'Progress'),
          BottomNavigationBarItem(icon: Icon(Icons.insights_rounded), label: 'Stats'),
        ],
      ),
    );
  }
}

class _WorkoutCategoriesTab extends StatelessWidget {
  const _WorkoutCategoriesTab();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Consumer<UserProvider>(
                        builder: (_, user, __) => Text(
                          'Ready to sweat? 💪',
                          style: GoogleFonts.inter(
                            fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ProfileScreen()),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.bgCard,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.person_outline, color: Colors.white54, size: 22),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('Choose your workout category',
                      style: GoogleFonts.inter(fontSize: 14, color: Colors.white54)),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.1,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final cat = workoutCategories[index];
                  return CategoryCard(
                    category: cat,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => WorkoutListScreen(category: cat),
                      ),
                    ),
                  );
                },
                childCount: workoutCategories.length,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}
