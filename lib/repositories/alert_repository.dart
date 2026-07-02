// lib/repositories/alert_repository.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/alert_model.dart';
import '../core/constants/app_constants.dart';

class AlertRepository {
  final FirebaseFirestore? _firestore;
  final FirebaseAuth? _auth;

  AlertRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  AlertRepository.local()
      : _firestore = null,
        _auth = null;

  String get _uid => _auth!.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get _alertsCollection =>
      _firestore!
          .collection(AppConstants.usersCollection)
          .doc(_uid)
          .collection(AppConstants.alertsCollection);

  Stream<List<AlertModel>> watchAlerts() {
    return _alertsCollection
        .orderBy('triggeredAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(AlertModel.fromFirestore).toList());
  }

  Stream<int> watchUnreadCount() {
    return _alertsCollection
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snap) => snap.docs.length);
  }

  Future<void> createAlert(AlertModel alert) async {
    final docRef = _alertsCollection.doc();
    await docRef.set(alert.toFirestore());
  }

  Future<void> markRead(String alertId) async {
    await _alertsCollection.doc(alertId).update({'isRead': true});
  }

  Future<void> markAllRead() async {
    final unread = await _alertsCollection
        .where('isRead', isEqualTo: false)
        .get();
    final batch = _firestore!.batch();
    for (final doc in unread.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  Future<void> deleteAlert(String alertId) async {
    await _alertsCollection.doc(alertId).delete();
  }
}
