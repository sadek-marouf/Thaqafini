class ExerciseModel {
  final String id; // 🔥 مهم للحذف والتعديل

  final String nameAr;
  final String category;
  final String intensity;
  final String intensityAr;
  final int duration;
  final List<int> suitableTrimester;
  final String benefitsAr;
  final String warningAr;
  final String imageUrl;
  final String videoUrl;

  ExerciseModel({
    required this.id,
    required this.nameAr,
    required this.category,
    required this.intensity,
    required this.intensityAr,
    required this.duration,
    required this.suitableTrimester,
    required this.benefitsAr,
    required this.warningAr,
    required this.imageUrl,
    required this.videoUrl,
  });

  factory ExerciseModel.fromMap(
      Map<String, dynamic> map,
      String id,
      ) {
    return ExerciseModel(
      id: id,
      nameAr: map['name_ar'] ?? '',
      category: map['category'] ?? '',
      intensity: map['intensity'] ?? 'Low',
      intensityAr: map['intensity_ar'] ?? '',
      duration: map['duration'] ?? 0,
      suitableTrimester:
      List<int>.from(map['suitable_trimester'] ?? []),
      benefitsAr: map['benefits_ar'] ?? '',
      warningAr: map['warning_ar'] ?? '',
      imageUrl: map['image_url'] ?? '',
      videoUrl: map['video_url'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name_ar': nameAr,
      'category': category,
      'intensity': intensity,
      'intensity_ar': intensityAr,
      'duration': duration,
      'suitable_trimester': suitableTrimester,
      'benefits_ar': benefitsAr,
      'warning_ar': warningAr,
      'image_url': imageUrl,
      'video_url': videoUrl,
    };
  }
}