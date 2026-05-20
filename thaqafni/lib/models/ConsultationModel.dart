import 'package:cloud_firestore/cloud_firestore.dart';

class ConsultationModel {
  final String? conId;
  final String prId;
  final String prName;
  final String dId;
  final String dName;
  final List<Map<String, dynamic>> messages; // نظام المحادثة متبادل
  final String status;
  final DateTime timestamp;
  final double? rating;
  final bool isRated;

  ConsultationModel({
    this.conId,
    required this.prId,
    required this.prName,
    required this.dId,
    required this.dName,
    required this.messages,
    required this.status,
    required this.timestamp,
    this.rating,
    this.isRated = false,
  });

  factory ConsultationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return ConsultationModel(
      conId: doc.id,
      prId: data['pr_id'] ?? '',
      prName: data['pr_name'] ?? 'مريضة',
      dId: data['d_id'] ?? '',
      dName: data['d_name'] ?? 'طبيب',
      // تحويل الرسائل من قائمة في الفايربيز
      messages: List<Map<String, dynamic>>.from(data['messages'] ?? []),
      status: data['status'] ?? 'pending',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      rating: (data['rating'] as num?)?.toDouble(),
      isRated: data['is_rated'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'pr_id': prId,
      'pr_name': prName,
      'd_id': dId,
      'd_name': dName,
      'messages': messages,
      'status': status,
      'timestamp': timestamp,
      'rating': rating,
      'is_rated': isRated,
    };
  }
}