import 'package:cloud_firestore/cloud_firestore.dart';

class VaccineModel {
  final String? id;
  final String name;
  final String type;
  final DateTime dateGiven;
  final DateTime nextDoseDate;
  final bool isCompleted;

  VaccineModel({
     this.id,
    required this.name,
    required this.type,
    required this.dateGiven,
    required this.nextDoseDate,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type,
      'dateGiven': Timestamp.fromDate(dateGiven),
      'nextDoseDate': Timestamp.fromDate(nextDoseDate),
      'isCompleted': isCompleted,
    };
  }

  factory VaccineModel.fromMap(String id, Map<String, dynamic> map) {
    final dateGivenValue = map['dateGiven'];
    final nextDoseValue = map['nextDoseDate'];

    DateTime dateGiven;
    DateTime nextDoseDate;

    if (dateGivenValue is Timestamp) {
      dateGiven = dateGivenValue.toDate();
    } else if (dateGivenValue is String) {
      dateGiven = DateTime.parse(dateGivenValue);
    } else {
      dateGiven = DateTime.now();
    }

    if (nextDoseValue is Timestamp) {
      nextDoseDate = nextDoseValue.toDate();
    } else if (nextDoseValue is String) {
      nextDoseDate = DateTime.parse(nextDoseValue);
    } else {
      nextDoseDate = DateTime.now();
    }

    return VaccineModel(
      id: id,
      name: map['name'] ?? '',
      type: map['type'] ?? '',
      dateGiven: dateGiven,
      nextDoseDate: nextDoseDate,
      isCompleted: map['isCompleted'] ?? false,
    );
  }
}