// lib/models/meter_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class MeterModel {
  final String id;
  final String name;
  final String type;
  final String icon;
  final String color;
  final String disco;
  final String tariffCategory;
  final int billingCycleStartDay;
  final DateTime createdAt;
  final bool isArchived;
  final String? customerId;
  final String? address;

  const MeterModel({
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
    required this.disco,
    required this.tariffCategory,
    required this.billingCycleStartDay,
    required this.createdAt,
    this.isArchived = false,
    this.customerId,
    this.address,
  });

  factory MeterModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return MeterModel(
      id: doc.id,
      name: data['name'] as String? ?? 'Meter',
      type: data['type'] as String? ?? 'home',
      icon: data['icon'] as String? ?? 'home',
      color: data['color'] as String? ?? '#F5A623',
      disco: data['disco'] as String? ?? 'LESCO',
      tariffCategory: data['tariffCategory'] as String? ?? 'protected',
      billingCycleStartDay: data['billingCycleStartDay'] as int? ?? 1,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isArchived: data['isArchived'] as bool? ?? false,
      customerId: data['customerId'] as String?,
      address: data['address'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'name': name,
    'type': type,
    'icon': icon,
    'color': color,
    'disco': disco,
    'tariffCategory': tariffCategory,
    'billingCycleStartDay': billingCycleStartDay,
    'createdAt': Timestamp.fromDate(createdAt),
    'isArchived': isArchived,
    if (customerId != null) 'customerId': customerId,
    if (address != null) 'address': address,
  };

  MeterModel copyWith({
    String? name, String? type, String? icon, String? color,
    String? disco, String? tariffCategory, int? billingCycleStartDay,
    bool? isArchived, String? customerId, String? address,
  }) => MeterModel(
    id: id,
    name: name ?? this.name,
    type: type ?? this.type,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    disco: disco ?? this.disco,
    tariffCategory: tariffCategory ?? this.tariffCategory,
    billingCycleStartDay: billingCycleStartDay ?? this.billingCycleStartDay,
    createdAt: createdAt,
    isArchived: isArchived ?? this.isArchived,
    customerId: customerId ?? this.customerId,
    address: address ?? this.address,
  );
}
