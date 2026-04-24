import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/workout_category.dart';
import '../widgets/workout_card.dart';
import 'workout_detail_screen.dart';

class WorkoutListScreen extends StatelessWidget {
  final WorkoutCategory category;
  const WorkoutListScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(category.name),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: category.gradient,
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: category.exercises.length,
        itemBuilder: (context, index) {
          final exercise = category.exercises[index];
          return WorkoutCard(
            exercise: exercise,
            gradient: category.gradient,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => WorkoutDetailScreen(
                  exercise: exercise,
                  categoryGradient: category.gradient,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
