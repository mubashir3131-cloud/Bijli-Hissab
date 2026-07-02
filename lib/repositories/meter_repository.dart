// lib/repositories/meter_repository.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/meter_model.dart';
import '../core/constants/app_constants.dart';

class MeterRepository {
  final FirebaseFirestore? _firestore;
  final FirebaseAuth? _auth;

  MeterRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  MeterRepository.local()
      : _firestore = null,
        _auth = null;

  String get _uid => _auth!.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get _metersCollection =>
      _firestore!
          .collection(AppConstants.usersCollection)
          .doc(_uid)
          .collection(AppConstants.metersCollection);

  /// Stream of all active (non-archived) meters for the current user
  Stream<List<MeterModel>> watchMeters() {
    return _metersCollection
        .where('isArchived', isEqualTo: false)
        .orderBy('createdAt')
        .snapshots()
        .map((snap) => snap.docs.map(MeterModel.fromFirestore).toList());
  }

  /// Stream of all meters including archived
  Stream<List<MeterModel>> watchAllMeters() {
    return _metersCollection
        .orderBy('createdAt')
        .snapshots()
        .map((snap) => snap.docs.map(MeterModel.fromFirestore).toList());
  }

  /// Get a single meter by ID
  Future<MeterModel?> getMeter(String meterId) async {
    final doc = await _metersCollection.doc(meterId).get();
    if (!doc.exists) return null;
    return MeterModel.fromFirestore(doc);
  }

  /// Add a new meter, returns the new meter's ID
  Future<String> addMeter(MeterModel meter) async {
    final docRef = _metersCollection.doc();
    final meterWithId = MeterModel(
      id: docRef.id,
      name: meter.name,
      type: meter.type,
      icon: meter.icon,
      color: meter.color,
      disco: meter.disco,
      tariffCategory: meter.tariffCategory,
      billingCycleStartDay: meter.billingCycleStartDay,
      createdAt: meter.createdAt,
      isArchived: false,
      customerId: meter.customerId,
      address: meter.address,
    );
    await docRef.set(meterWithId.toFirestore());
    return docRef.id;
  }

  /// Update an existing meter
  Future<void> updateMeter(MeterModel meter) async {
    await _metersCollection.doc(meter.id).update(meter.toFirestore());
  }

  /// Archive a meter (soft delete — preserves history)
  Future<void> archiveMeter(String meterId) async {
    await _metersCollection.doc(meterId).update({'isArchived': true});
  }

  /// Restore an archived meter
  Future<void> restoreMeter(String meterId) async {
    await _metersCollection.doc(meterId).update({'isArchived': false});
  }

  /// Hard delete a meter and all its subcollections
  /// Only call this when the user explicitly requests permanent deletion
  Future<void> deleteMeter(String meterId) async {
    final meterRef = _metersCollection.doc(meterId);

    // Delete readings subcollection
    final readings = await meterRef
        .collection(AppConstants.readingsCollection)
        .get();
    for (final r in readings.docs) {
      await r.reference.delete();
    }

    // Delete bills subcollection
    final bills = await meterRef
        .collection(AppConstants.billsCollection)
        .get();
    for (final b in bills.docs) {
      await b.reference.delete();
    }

    await meterRef.delete();
  }
}
