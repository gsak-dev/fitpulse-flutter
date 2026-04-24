import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'models/workout_log.dart';
import 'models/bmi_record.dart';
import 'providers/user_provider.dart';
import 'providers/workout_provider.dart';
import 'providers/progress_provider.dart';
import 'providers/bmi_provider.dart';
import 'theme/app_theme.dart';
import 'widgets/auth_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Lock orientation to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialise local Hive database
  await Hive.initFlutter();

  // Register type adapters (written manually — no build_runner needed)
  Hive.registerAdapter(WorkoutLogAdapter()); // typeId: 0
  Hive.registerAdapter(BMIRecordAdapter());  // typeId: 1

  // Open Hive boxes
  await Hive.openBox<WorkoutLog>('workout_logs');
  await Hive.openBox<BMIRecord>('bmi_records');
  await Hive.openBox('user_settings'); // key-value: weight, height

  runApp(const FitnessApp());
}

class FitnessApp extends StatelessWidget {
  const FitnessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => WorkoutProvider()),
        ChangeNotifierProvider(create: (_) => ProgressProvider()),
        ChangeNotifierProvider(create: (_) => BMIProvider()),
      ],
      child: MaterialApp(
        title: 'FitPulse',
        theme: AppTheme.darkTheme,
        debugShowCheckedModeBanner: false,
        home: const AuthWrapper(),
      ),
    );
  }
}
