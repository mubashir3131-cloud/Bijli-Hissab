// lib/models/alert_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class AlertModel {
  final String id;
  final String meterId;
  final String alertType; // 'tierCrossing', 'highUsage', 'monthlyReminder', 'abnormalReading'
  final String title;
  final String message;
  final DateTime triggeredAt;
  final bool isRead;

  const AlertModel({
    required this.id,
    required this.meterId,
    required this.alertType,
    required this.title,
    required this.message,
    required this.triggeredAt,
    this.isRead = false,
  });

  factory AlertModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return AlertModel(
      id: doc.id,
      meterId: data['meterId'] as String? ?? '',
      alertType: data['alertType'] as String? ?? 'info',
      title: data['title'] as String? ?? '',
      message: data['message'] as String? ?? '',
      triggeredAt: (data['triggeredAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isRead: data['isRead'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'meterId': meterId,
    'alertType': alertType,
    'title': title,
    'message': message,
    'triggeredAt': Timestamp.fromDate(triggeredAt),
    'isRead': isRead,
  };

  AlertModel copyWith({bool? isRead}) => AlertModel(
    id: id,
    meterId: meterId,
    alertType: alertType,
    title: title,
    message: message,
    triggeredAt: triggeredAt,
    isRead: isRead ?? this.isRead,
  );
}
