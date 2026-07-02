// lib/models/bill_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class BillModel {
  final String id;
  final String meterId;
  final String? readingId;
  final double unitsConsumed;
  final double energyCharge;
  final double fixedCharge;
  final double fpaAmount;
  final double qtaAmount;
  final double gstAmount;
  final double totalEstimatedBill;
  final DateTime billingCycleStart;
  final DateTime billingCycleEnd;
  final String tierAtTimeOfBill;
  final String discoAtTimeOfBill;
  final DateTime createdAt;
  final List<Map<String, dynamic>> slabBreakdown;

  const BillModel({
    required this.id,
    required this.meterId,
    this.readingId,
    required this.unitsConsumed,
    required this.energyCharge,
    required this.fixedCharge,
    required this.fpaAmount,
    required this.qtaAmount,
    required this.gstAmount,
    required this.totalEstimatedBill,
    required this.billingCycleStart,
    required this.billingCycleEnd,
    required this.tierAtTimeOfBill,
    required this.discoAtTimeOfBill,
    required this.createdAt,
    this.slabBreakdown = const [],
  });

  factory BillModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return BillModel(
      id: doc.id,
      meterId: data['meterId'] as String? ?? '',
      readingId: data['readingId'] as String?,
      unitsConsumed: (data['unitsConsumed'] as num?)?.toDouble() ?? 0,
      energyCharge: (data['energyCharge'] as num?)?.toDouble() ?? 0,
      fixedCharge: (data['fixedCharge'] as num?)?.toDouble() ?? 0,
      fpaAmount: (data['fpaAmount'] as num?)?.toDouble() ?? 0,
      qtaAmount: (data['qtaAmount'] as num?)?.toDouble() ?? 0,
      gstAmount: (data['gstAmount'] as num?)?.toDouble() ?? 0,
      totalEstimatedBill: (data['totalEstimatedBill'] as num?)?.toDouble() ?? 0,
      billingCycleStart: (data['billingCycleStart'] as Timestamp?)?.toDate() ?? DateTime.now(),
      billingCycleEnd: (data['billingCycleEnd'] as Timestamp?)?.toDate() ?? DateTime.now(),
      tierAtTimeOfBill: data['tierAtTimeOfBill'] as String? ?? 'protected',
      discoAtTimeOfBill: data['discoAtTimeOfBill'] as String? ?? 'LESCO',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      slabBreakdown: (data['slabBreakdown'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ?? [],
    );
  }

  Map<String, dynamic> toFirestore() => {
    'meterId': meterId,
    if (readingId != null) 'readingId': readingId,
    'unitsConsumed': unitsConsumed,
    'energyCharge': energyCharge,
    'fixedCharge': fixedCharge,
    'fpaAmount': fpaAmount,
    'qtaAmount': qtaAmount,
    'gstAmount': gstAmount,
    'totalEstimatedBill': totalEstimatedBill,
    'billingCycleStart': Timestamp.fromDate(billingCycleStart),
    'billingCycleEnd': Timestamp.fromDate(billingCycleEnd),
    'tierAtTimeOfBill': tierAtTimeOfBill,
    'discoAtTimeOfBill': discoAtTimeOfBill,
    'createdAt': Timestamp.fromDate(createdAt),
    'slabBreakdown': slabBreakdown,
  };
}
