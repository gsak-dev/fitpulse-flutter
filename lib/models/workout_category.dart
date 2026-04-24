import 'package:flutter/material.dart';
import 'exercise.dart';
import '../theme/app_theme.dart';

/// Represents a workout category (e.g. Chest, Legs, Beginner)
class WorkoutCategory {
  final String id;
  final String name;
  final IconData icon;
  final List<Color> gradient;
  final List<Exercise> exercises;

  const WorkoutCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.gradient,
    required this.exercises,
  });
}

// ─── Static workout data ────────────────────────────────────────────────────

final List<WorkoutCategory> workoutCategories = [
  WorkoutCategory(
    id: 'chest',
    name: 'Chest',
    icon: Icons.fitness_center,
    gradient: AppTheme.chest,
    exercises: [
      const Exercise(
          id: 'c1',
          name: 'Push-Ups',
          metValue: 8.0,
          videoPath: 'assets/videos/mixkit-man-doing-push-ups-731-hd-ready.mp4',
          description:
              'Start in a high plank with hands shoulder-width apart. Lower your chest to the floor, keeping your body straight, then push back up. Targets the pectorals, triceps, and shoulders.'),
      const Exercise(
          id: 'c2',
          name: 'Wide Push-Ups',
          metValue: 8.0,
          videoPath: 'assets/videos/Wide-push-ups.mp4',
          description:
              'Like a standard push-up but with hands placed wider than shoulder-width. This variation emphasises the outer chest muscles for a broader appearance.'),
      const Exercise(
          id: 'c3',
          name: 'Diamond Push-Ups',
          metValue: 9.0,
          videoPath: 'assets/videos/Diamond-push-ups.mp4',
          description:
              'Place hands together under your chest forming a diamond shape. This targets the inner chest and triceps intensely. Keep elbows close to your body throughout the movement.'),
      const Exercise(
          id: 'c4',
          name: 'Chest Dips',
          metValue: 8.0,
          videoPath: 'assets/videos/chest-dips.mp4',
          description:
              'Using parallel bars, lower your body by bending the elbows while leaning slightly forward to emphasise the chest. Push back up to full extension. Great for lower chest development.'),
    ],
  ),
  WorkoutCategory(
    id: 'back',
    name: 'Back',
    icon: Icons.accessibility_new,
    gradient: AppTheme.back,
    exercises: [
      const Exercise(
          id: 'b1',
          name: 'Pull-Ups',
          metValue: 8.0,
          videoPath: 'assets/videos/pull-ups.mp4',
          description:
              'Hang from a bar with palms facing away. Pull your chin above the bar by driving elbows down and back. Strengthens the latissimus dorsi, biceps, and rear delts.'),
      const Exercise(
          id: 'b2',
          name: 'Superman Hold',
          metValue: 3.5,
          videoPath: 'assets/videos/superman-hold.mp4',
          description:
              'Lie face down, extend arms overhead. Simultaneously lift your arms, chest, and legs off the floor. Hold the position to build lower-back endurance and spinal erector strength.'),
      const Exercise(
          id: 'b3',
          name: 'Inverted Rows',
          metValue: 5.0,
          videoPath: 'assets/videos/inverted-rows.mp4',
          description:
              'Lie under a low bar or table edge, grip overhand and pull your chest up to the bar. A great bodyweight substitute for rows that targets the mid-back and biceps.'),
      const Exercise(
          id: 'b4',
          name: 'Back Extensions',
          metValue: 4.0,
          videoPath: 'assets/videos/back-extensions.mp4',
          description:
              'Secure feet under a support, cross arms on chest, and hinge at the hips to lower your torso toward the floor. Then raise back up to parallel. Builds erector spinae and glute strength.'),
    ],
  ),
  WorkoutCategory(
    id: 'legs',
    name: 'Legs',
    icon: Icons.directions_run,
    gradient: AppTheme.legs,
    exercises: [
      const Exercise(
          id: 'l1',
          name: 'Squats',
          metValue: 5.0,
          videoPath: 'assets/videos/squats.mp4',
          description:
              'Stand feet shoulder-width apart, toes slightly out. Sit back and down until thighs are parallel to the floor, then drive through heels to stand. Trains quads, hamstrings, and glutes.'),
      const Exercise(
          id: 'l2',
          name: 'Lunges',
          metValue: 4.0,
          videoPath: 'assets/videos/lunges.mp4',
          description:
              'Step forward with one foot, lowering the back knee toward the floor until both knees are at 90 degrees. Push through the front heel to return. Improves balance and trains each leg independently.'),
      const Exercise(
          id: 'l3',
          name: 'Wall Sit',
          metValue: 4.0,
          videoPath: 'assets/videos/wall-sit.mp4',
          description:
              'Press your back against a wall and slide down until knees are at 90 degrees. Hold the position. Burns the quads intensely and builds static lower-body endurance.'),
      const Exercise(
          id: 'l4',
          name: 'Calf Raises',
          metValue: 3.5,
          videoPath: 'assets/videos/calf-raises.mp4',
          description:
              'Stand on the edge of a step (or flat ground), rise up on your toes as high as possible, then slowly lower back down. Isolates and strengthens the gastrocnemius and soleus.'),
    ],
  ),
  WorkoutCategory(
    id: 'abs',
    name: 'Abs',
    icon: Icons.sports_gymnastics,
    gradient: AppTheme.abs,
    exercises: [
      const Exercise(
          id: 'a1',
          name: 'Crunches',
          metValue: 5.0,
          videoPath: 'assets/videos/crunches.mp4',
          description:
              'Lie on your back, knees bent, hands lightly behind your head. Curl your upper body toward your knees using your abdominals. Slowly lower back down. Targets the rectus abdominis.'),
      const Exercise(
          id: 'a2',
          name: 'Plank',
          metValue: 4.0,
          videoPath: 'assets/videos/plank.mp4',
          description:
              'Hold a push-up position on forearms, keeping your body in a straight line from head to heels. Engage your core and glutes. The gold-standard isometric exercise for core stability.'),
      const Exercise(
          id: 'a3',
          name: 'Bicycle Crunches',
          metValue: 8.0,
          videoPath: 'assets/videos/bicycle-crunches.mp4',
          description:
              'Lie back, hands behind head, and alternate bringing opposite elbow to knee in a cycling motion. One of the most effective exercises for the obliques and upper abs combined.'),
      const Exercise(
          id: 'a4',
          name: 'Leg Raises',
          metValue: 5.0,
          videoPath: 'assets/videos/leg-raises.mp4',
          description:
              'Lie flat, hands under lower back for support. Raise both legs to 90 degrees, then lower them slowly without touching the floor. Hits the lower abs and hip flexors hard.'),
    ],
  ),
  WorkoutCategory(
    id: 'fullbody',
    name: 'Full Body',
    icon: Icons.flash_on,
    gradient: AppTheme.fullBody,
    exercises: [
      const Exercise(
          id: 'fb1',
          name: 'Burpees',
          metValue: 8.0,
          videoPath: 'assets/videos/burpees.mp4',
          description:
              'From standing, drop into a squat, kick legs back to plank, do a push-up, jump feet forward, then explode up with arms overhead. A full-body metabolic powerhouse.'),
      const Exercise(
          id: 'fb2',
          name: 'Mountain Climbers',
          metValue: 8.0,
          videoPath: 'assets/videos/mountain-climbers.mp4',
          description:
              'Start in a high plank and drive knees alternately toward your chest as fast as possible. Builds core, hip flexors, and cardiovascular endurance simultaneously.'),
      const Exercise(
          id: 'fb3',
          name: 'High Knees',
          metValue: 8.0,
          videoPath: 'assets/videos/high-knees.mp4',
          description:
              'Run in place bringing your knees up to hip height with each step. Drives heart rate up quickly while engaging the core, quads, and hip flexors. Great cardio warmup or HIIT drill.'),
      const Exercise(
          id: 'fb4',
          name: 'Jump Rope',
          metValue: 11.0,
          videoPath: 'assets/videos/jump-rope.mp4',
          description:
              'Mimic jump rope movement (with or without a rope) jumping on the balls of your feet. High calorie burn, excellent for coordination, rhythm, and cardiovascular fitness.'),
    ],
  ),
  WorkoutCategory(
    id: 'beginner',
    name: 'Beginner',
    icon: Icons.emoji_events_outlined,
    gradient: AppTheme.beginner,
    exercises: [
      const Exercise(
          id: 'bg1',
          name: 'Jumping Jacks',
          metValue: 7.0,
          videoPath: 'assets/videos/jumping-jacks.mp4',
          description:
              'Jump your feet out to shoulder-width while raising arms overhead, then jump back together. A classic beginner cardio exercise that also improves coordination and gets the heart pumping.'),
      const Exercise(
          id: 'bg2',
          name: 'Wall Push-Ups',
          metValue: 3.5,
          videoPath: 'assets/videos/wall-push-ups.mp4',
          description:
              'Stand arm-length from a wall, place palms flat on it, and do push-up motions against the wall. Perfect for beginners to build chest and tricep strength with less bodyweight resistance.'),
      const Exercise(
          id: 'bg3',
          name: 'Glute Bridges',
          metValue: 3.0,
          videoPath: 'assets/videos/glute-bridges.mp4',
          description:
              'Lie on your back, knees bent, feet flat. Press through your heels to lift your hips toward the ceiling, squeezing your glutes at the top. Then lower back down. Beginner-friendly glute builder.'),
      const Exercise(
          id: 'bg4',
          name: 'Seated Leg Raises',
          metValue: 2.0,
          videoPath: 'assets/videos/seated-leg-raises.mp4',
          description:
              'Sit on a chair edge, hands gripping the sides. Straighten one leg and hold it raised at hip height for a few seconds, then switch. Gently activates the lower abs and hip flexors.'),
    ],
  ),
  WorkoutCategory(
    id: 'intermediate',
    name: 'Intermediate',
    icon: Icons.trending_up,
    gradient: AppTheme.intermediate,
    exercises: [
      const Exercise(
          id: 'im1',
          name: 'Jump Squats',
          metValue: 7.0,
          videoPath: 'assets/videos/jump-squats.mp4',
          description:
              'Perform a regular squat then explode off the ground at the top, landing softly back into the squat position. Adds a plyometric challenge to leg day, burning more calories than standard squats.'),
      const Exercise(
          id: 'im2',
          name: 'Pike Push-Ups',
          metValue: 6.0,
          videoPath: 'assets/videos/pike-push-ups.mp4',
          description:
              'From a downward-dog position, bend elbows to lower your head toward the floor, then push back up. Targets the shoulders and triceps far more than a regular push-up.'),
      const Exercise(
          id: 'im3',
          name: 'Russian Twists',
          metValue: 5.0,
          videoPath: 'assets/videos/russian-twists.mp4',
          description:
              'Sit with knees bent, lean back slightly, and rotate your torso side to side. Optionally hold weight or bring hands together. Challenges the obliques and improves rotational power.'),
      const Exercise(
          id: 'im4',
          name: 'Box Jumps',
          metValue: 8.0,
          videoPath: 'assets/videos/box-jumps.mp4',
          description:
              'Stand in front of a sturdy box or step, swing arms and jump onto it landing softly with bent knees. Step down and repeat. Builds explosive leg power and cardiovascular capacity.'),
    ],
  ),
  WorkoutCategory(
    id: 'advanced',
    name: 'Advanced',
    icon: Icons.local_fire_department,
    gradient: AppTheme.advanced,
    exercises: [
      const Exercise(
          id: 'av1',
          name: 'Pistol Squats',
          metValue: 8.0,
          videoPath: 'assets/videos/pistol-squats.mp4',
          description:
              'Stand on one leg and lower yourself to a full squat on that single leg, keeping the other leg extended. Demands extreme balance, hip mobility, and single-leg strength. Master of leg exercises.'),
      const Exercise(
          id: 'av2',
          name: 'Handstand Push-Ups',
          metValue: 10.0,
          videoPath: 'assets/videos/handstand-push-ups.mp4',
          description:
              'Kick into a handstand against a wall, then bend elbows to lower your head toward the floor and press back up. Requires serious shoulder strength and body control.'),
      const Exercise(
          id: 'av3',
          name: 'Dragon Flag',
          metValue: 8.0,
          videoPath: 'assets/videos/dragon-flag.mp4',
          description:
              'Lie on a bench, grip edge behind head. Raise your body until only shoulders touch the bench, forming a straight line. Lower slowly. One of the hardest core exercises, popularised by Bruce Lee.'),
      const Exercise(
          id: 'av4',
          name: 'L-Sit Hold',
          metValue: 6.0,
          videoPath: 'assets/videos/l-sit-hold.mp4',
          description:
              'Support yourself on parallel bars (or the floor), and lift your straight legs to horizontal while keeping your arms straight. A brutal static hold for core compression and tricep endurance.'),
    ],
  ),
];