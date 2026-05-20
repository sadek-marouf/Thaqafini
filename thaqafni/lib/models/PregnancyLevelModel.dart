class PregnancyLevelModel {

  final String id;   // 👈 مهم جداً
  final int week;
  final String title;
  final String babySize;
  final String description;
  final String motherChanges;
  final String tips;

  PregnancyLevelModel({
    required this.id,
    required this.week,
    required this.title,
    required this.babySize,
    required this.description,
    required this.motherChanges,
    required this.tips,
  });

  factory PregnancyLevelModel.fromMap(
      Map<String, dynamic> map,
      String id,
      ) {
    return PregnancyLevelModel(
      id: id,
      week: map['week'] ?? 0,
      title: map['title'] ?? '',
      babySize: map['babySize'] ?? '',
      description: map['description'] ?? '',
      motherChanges: map['motherChanges'] ?? '',
      tips: map['tips'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'week': week,
      'title': title,
      'babySize': babySize,
      'description': description,
      'motherChanges': motherChanges,
      'tips': tips,
    };
  }
}