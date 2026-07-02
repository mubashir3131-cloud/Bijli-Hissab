// lib/models/reading_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class ReadingModel {
  final String id;
  final String meterId;
  final double readingValue;
  final DateTime readingDate;
  final double? unitsConsumed;
  final bool isManualEntry;
  final bool isMeterReplacement;
  final DateTime createdAt;
  final String? notes;

  const ReadingModel({
    required this.id,
    required this.meterId,
    required this.readingValue,
    required this.readingDate,
    this.unitsConsumed,
    required this.isManualEntry,
    this.isMeterReplacement = false,
    required this.createdAt,
    this.notes,
  });

  factory ReadingModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return ReadingModel(
      id: doc.id,
      meterId: data['meterId'] as String? ?? '',
      readingValue: (data['readingValue'] as num?)?.toDouble() ?? 0,
      readingDate: (data['readingDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      unitsConsumed: (data['unitsConsumed'] as num?)?.toDouble(),
      isManualEntry: data['isManualEntry'] as bool? ?? true,
      isMeterReplacement: data['isMeterReplacement'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      notes: data['notes'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'meterId': meterId,
    'readingValue': readingValue,
    'readingDate': Timestamp.fromDate(readingDate),
    if (unitsConsumed != null) 'unitsConsumed': unitsConsumed,
    'isManualEntry': isManualEntry,
    'isMeterReplacement': isMeterReplacement,
    'createdAt': Timestamp.fromDate(createdAt),
    if (notes != null) 'notes': notes,
  };
}
