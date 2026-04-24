# FitPulse — Flutter Fitness App

A fully offline Flutter fitness MVP with dark theme UI, Hive local storage, Provider state management, and fl_chart statistics.

## 🚀 Setup Instructions

Since Flutter isn't yet installed, follow these steps:

### 1. Install Flutter SDK
Download from **https://flutter.dev/docs/get-started/install/windows** and add it to your system PATH.

### 2. Verify installation
```powershell
flutter doctor
```

### 3. Scaffold the project (platform files)
In the project directory (`MAD Mpr\`):
```powershell
flutter create --org com.madmpr --project-name fitness_app .
```
> When prompted about conflicts with **pubspec.yaml** and **lib/main.dart**, choose **No** (keep existing).

### 4. Install dependencies
```powershell
flutter pub get
```

### 5. Run the app
```powershell
flutter run
```
Connect an Android device (USB debugging on) or start an Android emulator first.

---

## 📁 Project Structure
```
lib/
├── main.dart                    # App entry, Hive init, MultiProvider
├── theme/app_theme.dart         # Dark theme + colour palette
├── models/
│   ├── exercise.dart            # Exercise with MET value
│   ├── workout_category.dart    # 8 categories × 4 exercises each
│   ├── workout_log.dart         # Hive model (typeId: 0)
│   └── bmi_record.dart          # Hive model (typeId: 1)
├── providers/
│   ├── user_provider.dart       # Weight/height → Hive
│   ├── workout_provider.dart    # Timer (Timer.periodic) + MET calc
│   ├── progress_provider.dart   # Logs, streak, weekly data
│   └── bmi_provider.dart        # BMI calc + history
├── screens/
│   ├── home_screen.dart         # Bottom nav + category grid
│   ├── workout_list_screen.dart # Exercise list per category
│   ├── workout_detail_screen.dart # Timer + demo + controls
│   ├── bmi_calculator_screen.dart # BMI form + result + history
│   ├── progress_screen.dart     # Streak + totals + log list
│   └── statistics_screen.dart   # 3 chart cards
└── widgets/
    ├── category_card.dart
    ├── workout_card.dart
    ├── circular_countdown_timer.dart  # CustomPainter arc
    ├── bmi_result_card.dart     # Color result + scale bar
    ├── weekly_calories_chart.dart     # fl_chart BarChart
    ├── workout_time_chart.dart        # fl_chart LineChart
    └── bmi_history_chart.dart         # fl_chart LineChart + ref lines
```

## 🔑 Key Formulas
| Feature | Formula |
|---|---|
| Calories | `MET × weight(kg) × duration(hours)` |
| BMI | `weight(kg) / height(m)²` |
| Streak | Consecutive calendar days with ≥1 workout; resets if gap > 1 day |

## 📦 Dependencies
| Package | Purpose |
|---|---|
| `hive` + `hive_flutter` | Offline local storage |
| `provider` | State management |
| `fl_chart` | Statistics charts |
| `google_fonts` | Inter typeface |
| `intl` | Date formatting |
