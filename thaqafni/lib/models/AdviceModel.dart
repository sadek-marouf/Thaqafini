class AdviceModel {
  final String id;
  final String text;

  AdviceModel({required this.id, required this.text});

  factory AdviceModel.fromMap(Map<String, dynamic> map, String id) {
    return AdviceModel(
      id: id,
      text: map['text'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'text': text,
    };
  }
}