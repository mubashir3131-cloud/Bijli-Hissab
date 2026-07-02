// lib/repositories/reading_repository.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/reading_model.dart';
import '../core/constants/app_constants.dart';

class ReadingRepository {
  final FirebaseFirestore? _firestore;
  final FirebaseAuth? _auth;

  ReadingRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  ReadingRepository.local()
      : _firestore = null,
        _auth = null;

  String get _uid => _auth!.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> _readingsCollection(String meterId) =>
      _firestore!
          .collection(AppConstants.usersCollection)
          .doc(_uid)
          .collection(AppConstants.metersCollection)
          .doc(meterId)
          .collection(AppConstants.readingsCollection);

  /// Stream of readings for a meter, ordered by date (newest first)
  Stream<List<ReadingModel>> watchReadings(String meterId) {
    return _readingsCollection(meterId)
        .orderBy('readingDate', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(ReadingModel.fromFirestore).toList());
  }

  /// Get readings for a meter, ordered by date
  Future<List<ReadingModel>> getReadings(String meterId) async {
    final snap = await _readingsCollection(meterId)
        .orderBy('readingDate', descending: false)
        .get();
    return snap.docs.map(ReadingModel.fromFirestore).toList();
  }

  /// Get the most recent reading for a meter
  Future<ReadingModel?> getLatestReading(String meterId) async {
    final snap = await _readingsCollection(meterId)
        .orderBy('readingDate', descending: true)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return ReadingModel.fromFirestore(snap.docs.first);
  }

  /// Get readings within a date range
  Future<List<ReadingModel>> getReadingsInRange(
    String meterId,
    DateTime from,
    DateTime to,
  ) async {
    final snap = await _readingsCollection(meterId)
        .where('readingDate', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
        .where('readingDate', isLessThanOrEqualTo: Timestamp.fromDate(to))
        .orderBy('readingDate')
        .get();
    return snap.docs.map(ReadingModel.fromFirestore).toList();
  }

  /// Add a new reading, returns the new reading's ID
  Future<String> addReading(ReadingModel reading) async {
    final docRef = _readingsCollection(reading.meterId).doc();
    final r = ReadingModel(
      id: docRef.id,
      meterId: reading.meterId,
      readingValue: reading.readingValue,
      readingDate: reading.readingDate,
      unitsConsumed: reading.unitsConsumed,
      isManualEntry: reading.isManualEntry,
      isMeterReplacement: reading.isMeterReplacement,
      createdAt: DateTime.now(),
      notes: reading.notes,
    );
    await docRef.set(r.toFirestore());
    return docRef.id;
  }

  /// Update an existing reading
  Future<void> updateReading(ReadingModel reading) async {
    await _readingsCollection(reading.meterId)
        .doc(reading.id)
        .update(reading.toFirestore());
  }

  /// Delete a reading
  Future<void> deleteReading(String meterId, String readingId) async {
    await _readingsCollection(meterId).doc(readingId).delete();
  }

  /// Check if a reading already exists for a given date (duplicate check)
  Future<bool> readingExistsForDate(String meterId, DateTime date) async {
    final dayStart = DateTime(date.year, date.month, date.day);
    final dayEnd = DateTime(date.year, date.month, date.day, 23, 59, 59);
    final snap = await _readingsCollection(meterId)
        .where('readingDate', isGreaterThanOrEqualTo: Timestamp.fromDate(dayStart))
        .where('readingDate', isLessThanOrEqualTo: Timestamp.fromDate(dayEnd))
        .limit(1)
        .get();
    return snap.docs.isNotEmpty;
  }
}
