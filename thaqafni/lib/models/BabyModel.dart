import 'package:cloud_firestore/cloud_firestore.dart';

class BabyModel {
  final String id;
  final String parentId;
  final String name;
  final DateTime birthDate;
  final String gender;

  const BabyModel({
    required this.id,
    required this.parentId,
    required this.name,
    required this.birthDate,
    required this.gender,
  });

  BabyModel copyWith({
    String? id,
    String? parentId,
    String? name,
    DateTime? birthDate,
    String? gender,
  }) {
    return BabyModel(
      id: id ?? this.id,
      parentId: parentId ?? this.parentId,
      name: name ?? this.name,
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'parentId': parentId,
      'name': name,
      'birthDate': Timestamp.fromDate(birthDate),
      'gender': gender,
    };
  }

  factory BabyModel.fromFirestore(String id, Map<String, dynamic> map) {
    final birth = map['birthDate'];

    DateTime birthDate;

    if (birth is Timestamp) {
      birthDate = birth.toDate();
    } else if (birth is String) {
      birthDate = DateTime.parse(birth);
    } else {
      birthDate = DateTime.now();
    }

    return BabyModel(
      id: id,
      parentId: map['parentId'] ?? '',
      name: map['name'] ?? '',
      birthDate: birthDate,
      gender: map['gender'] ?? 'male',
    );
  }
}

class GrowthRecord {
  final String id;
  final DateTime date;
  final double weight;
  final double height;
  final double? headCircumference;

  const GrowthRecord({
    required this.id,
    required this.date,
    required this.weight,
    required this.height,
    this.headCircumference,
  });

  Map<String, dynamic> toMap() {
    return {
      'date': Timestamp.fromDate(date),
      'weight': weight,
      'height': height,
      'headCircumference': headCircumference,
    };
  }

  factory GrowthRecord.fromMap(String id, Map<String, dynamic> map) {
    final dateValue = map['date'];

    DateTime date;

    if (dateValue is Timestamp) {
      date = dateValue.toDate();
    } else if (dateValue is String) {
      date = DateTime.parse(dateValue);
    } else {
      date = DateTime.now();
    }

    return GrowthRecord(
      id: id,
      date: date,
      weight: (map['weight'] ?? 0).toDouble(),
      height: (map['height'] ?? 0).toDouble(),
      headCircumference: map['headCircumference'] != null
          ? (map['headCircumference']).toDouble()
          : null,
    );
  }
}