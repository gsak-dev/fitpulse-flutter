import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

import '../models/exercise.dart';
import '../models/workout_log.dart';
import '../providers/user_provider.dart';
import '../providers/workout_provider.dart';
import '../providers/progress_provider.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../widgets/circular_countdown_timer.dart';

class WorkoutDetailScreen extends StatefulWidget {
  final Exercise exercise;
  final List<Color> categoryGradient;

  const WorkoutDetailScreen({
    super.key,
    required this.exercise,
    required this.categoryGradient,
  });

  @override
  State<WorkoutDetailScreen> createState() => _WorkoutDetailScreenState();
}

class _WorkoutDetailScreenState extends State<WorkoutDetailScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  VideoPlayerController? _videoController;
  bool _completionShown = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    // Register exercise with provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WorkoutProvider>().setExercise(widget.exercise);
    });

    // Initialise video player if a video path is provided
    if (widget.exercise.videoPath != null) {
      _videoController = VideoPlayerController.asset(widget.exercise.videoPath!)
        ..initialize().then((_) {
          // Ensure the first frame is shown after the video is initialised
          setState(() {});
        })
        ..setLooping(true)
        ..play();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  void _showCompletionSheet(double calories) {
    if (_completionShown) return;
    _completionShown = true;

    // Trigger haptic feedback on completion
    NotificationService.onTimerComplete();

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bgCard,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      isDismissible: false,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: AppTheme.success, size: 64),
            const SizedBox(height: 12),
            Text('Workout Complete!',
                style: GoogleFonts.inter(
                    fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 8),
            Text('${calories.toStringAsFixed(1)} kcal burned',
                style: GoogleFonts.inter(fontSize: 32,
                    fontWeight: FontWeight.w700, color: AppTheme.success)),
            const SizedBox(height: 4),
            Text(widget.exercise.name,
                style: GoogleFonts.inter(fontSize: 15, color: Colors.white54)),
            const SizedBox(height: 28),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _completionShown = false;
                    context.read<WorkoutProvider>().reset();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white54,
                    side: const BorderSide(color: Colors.white24),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Dismiss'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    final log = WorkoutLog(
                      exerciseName: widget.exercise.name,
                      date: DateTime.now(),
                      durationSeconds:
                          context.read<WorkoutProvider>().totalSeconds,
                      caloriesBurned: calories,
                    );
                    await context.read<ProgressProvider>().addLog(log);
                    if (mounted) {
                      Navigator.pop(context); // close sheet
                      Navigator.pop(context); // go back to list
                    }
                  },
                  child: const Text('Save & Exit'),
                ),
              ),
            ]),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoPlayer() {
    if (_videoController != null && _videoController!.value.isInitialized) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: AspectRatio(
          aspectRatio: _videoController!.value.aspectRatio,
          child: VideoPlayer(_videoController!),
        ),
      );
    }
    // Show a loading indicator while the video initialises
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: CircularProgressIndicator(color: AppTheme.primary),
      ),
    );
  }

  /// Video demo placeholder — replace the asset path below
  /// with your own video file for each exercise.
  Widget _buildVideoPlaceholder() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (_, __) => Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: widget.categoryGradient.map((c) =>
              c.withOpacity(0.3 + 0.2 * _pulseController.value)).toList(),
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: Colors.white12, width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.videocam_rounded,
                size: 48,
                color: Colors.white.withOpacity(0.5 + 0.3 * _pulseController.value)),
            const SizedBox(height: 8),
            Text(widget.exercise.name,
                style: GoogleFonts.inter(
                    fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white70)),
            const SizedBox(height: 4),
            const Text('Demo Video (Not Added)',
                style: TextStyle(color: Colors.white38, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.exercise.name)),
      body: Consumer2<WorkoutProvider, UserProvider>(
        builder: (context, workout, user, _) {
          // Show completion sheet when timer finishes
          if (workout.isCompleted && !_completionShown) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              final cal = workout.calculateCalories(user.weightKg);
              _showCompletionSheet(cal);
            });
          }

          // Reset flag when workout is reset
          if (!workout.isCompleted && _completionShown) {
            _completionShown = false;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Demo video player or placeholder ───────────────
                if (widget.exercise.videoPath != null)
                  _buildVideoPlayer()
                else
                  _buildVideoPlaceholder(),

                const SizedBox(height: 20),

                // ── Description ───────────────────────────────────
                Text('Description',
                    style: GoogleFonts.inter(
                        fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.bgCard,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(widget.exercise.description,
                      style: GoogleFonts.inter(
                          fontSize: 13, color: Colors.white70, height: 1.5)),
                ),

                const SizedBox(height: 8),
                // MET info
                Row(children: [
                  const Icon(Icons.local_fire_department,
                      size: 16, color: AppTheme.warning),
                  const SizedBox(width: 4),
                  Text('MET Value: ${widget.exercise.metValue}',
                      style: GoogleFonts.inter(fontSize: 12, color: Colors.white54)),
                  const SizedBox(width: 16),
                  const Icon(Icons.timer_outlined, size: 16, color: AppTheme.accent),
                  const SizedBox(width: 4),
                  Text('~${workout.calculateCalories(user.weightKg).toStringAsFixed(0)} kcal est.',
                      style: GoogleFonts.inter(fontSize: 12, color: Colors.white54)),
                ]),

                const SizedBox(height: 24),

                // ── Duration selector ─────────────────────────────
                Text('Duration',
                    style: GoogleFonts.inter(
                        fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                const SizedBox(height: 10),
                _DurationSelector(exercise: widget.exercise),

                const SizedBox(height: 16),

                // ── Rest interval selector ────────────────────────
                Text('Rest Interval',
                    style: GoogleFonts.inter(
                        fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                const SizedBox(height: 10),
                _RestSelector(),

                const SizedBox(height: 32),

                // ── Countdown timer (exercise or rest) ────────────
                if (workout.isResting) ...[
                  // REST PHASE UI
                  Center(
                    child: Column(
                      children: [
                        Text('REST',
                            style: GoogleFonts.inter(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.success,
                                letterSpacing: 4)),
                        const SizedBox(height: 12),
                        CircularCountdownTimer(
                          totalSeconds: workout.restSeconds,
                          remainingSeconds: workout.restRemaining,
                          color: AppTheme.success,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: workout.skipRest,
                          icon: const Icon(Icons.skip_next, size: 20),
                          label: const Text('Skip Rest'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.success.withOpacity(0.2),
                            foregroundColor: AppTheme.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  // EXERCISE PHASE UI
                  Center(
                    child: CircularCountdownTimer(
                      totalSeconds: workout.totalSeconds,
                      remainingSeconds: workout.remainingSeconds,
                      color: widget.categoryGradient.first,
                    ),
                  ),
                ],

                const SizedBox(height: 32),

                // ── Controls ──────────────────────────────────────
                if (!workout.isResting)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Reset
                      _ControlButton(
                        icon: Icons.replay_rounded,
                        label: 'Reset',
                        color: Colors.white24,
                        onTap: workout.reset,
                      ),
                      // Start / Pause
                      _ControlButton(
                        icon: workout.isRunning
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        label: workout.isRunning ? 'Pause' : 'Start',
                        color: widget.categoryGradient.first,
                        large: true,
                        onTap: workout.isRunning ? workout.pause : workout.start,
                      ),
                      // Spacer for symmetry
                      const SizedBox(width: 64),
                    ],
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

// ─── Duration Selector chips ─────────────────────────────────────────────────

class _DurationSelector extends StatelessWidget {
  final Exercise exercise;
  const _DurationSelector({required this.exercise});

  @override
  Widget build(BuildContext context) {
    final workout = context.watch<WorkoutProvider>();
    final options = [...exercise.durationOptions, -1]; // -1 = Custom

    return Wrap(
      spacing: 8,
      children: options.map((secs) {
        final isCustom = secs == -1;
        final label = isCustom ? 'Custom' : '${secs}s';
        final isSelected = !isCustom && workout.totalSeconds == secs;
        return ChoiceChip(
          label: Text(label),
          selected: isSelected,
          selectedColor: AppTheme.primary.withOpacity(0.8),
          backgroundColor: AppTheme.bgSurface,
          labelStyle: TextStyle(
              color: isSelected ? Colors.white : Colors.white54, fontSize: 13),
          onSelected: (_) {
            if (isCustom) {
              _showCustomDialog(context, workout);
            } else {
              workout.setDuration(secs);
            }
          },
        );
      }).toList(),
    );
  }

  void _showCustomDialog(BuildContext context, WorkoutProvider workout) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        title: const Text('Custom Duration', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Seconds'),
          style: const TextStyle(color: Colors.white),
          autofocus: true,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final v = int.tryParse(ctrl.text);
              if (v != null && v > 0) workout.setDuration(v);
              Navigator.pop(context);
            },
            child: const Text('Set'),
          ),
        ],
      ),
    );
  }
}

// ─── Rest interval selector ──────────────────────────────────────────────────

class _RestSelector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final workout = context.watch<WorkoutProvider>();
    final options = [0, 10, 15, 30]; // 0 = None

    return Wrap(
      spacing: 8,
      children: options.map((secs) {
        final label = secs == 0 ? 'None' : '${secs}s';
        final isSelected = workout.restSeconds == secs;
        return ChoiceChip(
          label: Text(label),
          selected: isSelected,
          selectedColor: AppTheme.success.withOpacity(0.7),
          backgroundColor: AppTheme.bgSurface,
          labelStyle: TextStyle(
              color: isSelected ? Colors.white : Colors.white54, fontSize: 13),
          onSelected: (_) => workout.setRestDuration(secs),
        );
      }).toList(),
    );
  }
}

// ─── Control button ───────────────────────────────────────────────────────────

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool large;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    final size = large ? 72.0 : 56.0;
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.15),
              border: Border.all(color: color, width: 2),
            ),
            child: Icon(icon, color: color, size: large ? 36 : 28),
          ),
        ),
        const SizedBox(height: 6),
        Text(label,
            style: GoogleFonts.inter(fontSize: 11, color: Colors.white54)),
      ],
    );
  }
}
