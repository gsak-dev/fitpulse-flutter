/// Exercise model — represents a single workout exercise
class Exercise {
  final String id;
  final String name;
  final String description;

  /// MET (Metabolic Equivalent of Task) value used for calorie calculation.
  /// Calories = MET × weight(kg) × duration(hours)
  final double metValue;

  /// Preset duration options in seconds (e.g. 30, 45, 60)
  final List<int> durationOptions;

  /// Optional path to a local demo video asset
  final String? videoPath;

  const Exercise({
    required this.id,
    required this.name,
    required this.description,
    required this.metValue,
    this.durationOptions = const [30, 45, 60],
    this.videoPath,
  });
}
