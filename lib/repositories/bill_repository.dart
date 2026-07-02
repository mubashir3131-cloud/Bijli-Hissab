// lib/repositories/bill_repository.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/bill_model.dart';
import '../core/constants/app_constants.dart';

class BillRepository {
  final FirebaseFirestore? _firestore;
  final FirebaseAuth? _auth;

  BillRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  BillRepository.local()
      : _firestore = null,
        _auth = null;

  String get _uid => _auth!.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> _billsCollection(String meterId) =>
      _firestore!
          .collection(AppConstants.usersCollection)
          .doc(_uid)
          .collection(AppConstants.metersCollection)
          .doc(meterId)
          .collection(AppConstants.billsCollection);

  Stream<List<BillModel>> watchBills(String meterId) {
    return _billsCollection(meterId)
        .orderBy('billingCycleStart', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(BillModel.fromFirestore).toList());
  }

  Future<List<BillModel>> getBills(String meterId) async {
    final snap = await _billsCollection(meterId)
        .orderBy('billingCycleStart', descending: true)
        .get();
    return snap.docs.map(BillModel.fromFirestore).toList();
  }

  Future<String> saveBill(BillModel bill) async {
    final docRef = _billsCollection(bill.meterId).doc();
    await docRef.set(bill.toFirestore());
    return docRef.id;
  }

  Future<void> deleteBill(String meterId, String billId) async {
    await _billsCollection(meterId).doc(billId).delete();
  }

  /// Get bills for a specific year (for yearly summary)
  Future<List<BillModel>> getBillsForYear(String meterId, int year) async {
    final yearStart = DateTime(year, 1, 1);
    final yearEnd = DateTime(year, 12, 31, 23, 59, 59);
    final snap = await _billsCollection(meterId)
        .where('billingCycleStart', isGreaterThanOrEqualTo: Timestamp.fromDate(yearStart))
        .where('billingCycleStart', isLessThanOrEqualTo: Timestamp.fromDate(yearEnd))
        .orderBy('billingCycleStart')
        .get();
    return snap.docs.map(BillModel.fromFirestore).toList();
  }
}
