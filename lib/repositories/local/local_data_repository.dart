// lib/repositories/local/local_data_repository.dart
// Development/demo repositories used on Flutter Web before Firebase is configured.
// Data is stored in SharedPreferences so the app can be tested without a live
// Firebase project. Production Android/iOS still uses the Firebase repositories.

import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/alert_model.dart';
import '../../models/bill_model.dart';
import '../../models/meter_model.dart';
import '../../models/reading_model.dart';
import '../alert_repository.dart';
import '../bill_repository.dart';
import '../meter_repository.dart';
import '../reading_repository.dart';

class LocalDataStore {
  LocalDataStore(this._prefs) {
    _load();
    _emitAll();
  }

  static const _metersKey = 'demo_meters_v1';
  static const _readingsKey = 'demo_readings_v1';
  static const _billsKey = 'demo_bills_v1';
  static const _alertsKey = 'demo_alerts_v1';

  final SharedPreferences _prefs;

  final List<MeterModel> _meters = [];
  final List<ReadingModel> _readings = [];
  final List<BillModel> _bills = [];
  final List<AlertModel> _alerts = [];

  final _metersController = StreamController<List<MeterModel>>.broadcast();
  final _alertsController = StreamController<List<AlertModel>>.broadcast();
  final _unreadCountController = StreamController<int>.broadcast();
  final Map<String, StreamController<List<ReadingModel>>> _readingControllers = {};
  final Map<String, StreamController<List<BillModel>>> _billControllers = {};

  void dispose() {
    _metersController.close();
    _alertsController.close();
    _unreadCountController.close();
    for (final c in _readingControllers.values) {
      c.close();
    }
    for (final c in _billControllers.values) {
      c.close();
    }
  }

  Stream<List<MeterModel>> watchMeters({bool includeArchived = false}) async* {
    yield _visibleMeters(includeArchived: includeArchived);
    yield* _metersController.stream
        .map((_) => _visibleMeters(includeArchived: includeArchived));
  }

  Stream<List<ReadingModel>> watchReadings(String meterId) async* {
    yield _readingsFor(meterId, newestFirst: true);
    yield* _readingController(meterId).stream;
  }

  Stream<List<BillModel>> watchBills(String meterId) async* {
    yield _billsFor(meterId);
    yield* _billController(meterId).stream;
  }

  Stream<List<AlertModel>> watchAlerts() async* {
    yield _alertsSorted();
    yield* _alertsController.stream;
  }

  Stream<int> watchUnreadCount() async* {
    yield _alerts.where((a) => !a.isRead).length;
    yield* _unreadCountController.stream;
  }

  Future<String> addMeter(MeterModel meter) async {
    final id = _id('meter');
    _meters.add(MeterModel(
      id: id,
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
    ));
    await _saveMeters();
    _emitMeters();
    return id;
  }

  Future<void> updateMeter(MeterModel meter) async {
    final index = _meters.indexWhere((m) => m.id == meter.id);
    if (index == -1) return;
    _meters[index] = meter;
    await _saveMeters();
    _emitMeters();
  }

  Future<void> archiveMeter(String meterId) async {
    final index = _meters.indexWhere((m) => m.id == meterId);
    if (index == -1) return;
    _meters[index] = _meters[index].copyWith(isArchived: true);
    await _saveMeters();
    _emitMeters();
  }

  Future<void> restoreMeter(String meterId) async {
    final index = _meters.indexWhere((m) => m.id == meterId);
    if (index == -1) return;
    _meters[index] = _meters[index].copyWith(isArchived: false);
    await _saveMeters();
    _emitMeters();
  }

  Future<void> deleteMeter(String meterId) async {
    _meters.removeWhere((m) => m.id == meterId);
    _readings.removeWhere((r) => r.meterId == meterId);
    _bills.removeWhere((b) => b.meterId == meterId);
    await Future.wait([_saveMeters(), _saveReadings(), _saveBills()]);
    _emitMeters();
    _emitReadings(meterId);
    _emitBills(meterId);
  }

  Future<MeterModel?> getMeter(String meterId) async {
    try {
      return _meters.firstWhere((m) => m.id == meterId);
    } catch (_) {
      return null;
    }
  }

  Future<String> addReading(ReadingModel reading) async {
    final id = _id('reading');
    _readings.add(ReadingModel(
      id: id,
      meterId: reading.meterId,
      readingValue: reading.readingValue,
      readingDate: reading.readingDate,
      unitsConsumed: reading.unitsConsumed,
      isManualEntry: reading.isManualEntry,
      isMeterReplacement: reading.isMeterReplacement,
      createdAt: reading.createdAt,
      notes: reading.notes,
    ));
    await _saveReadings();
    _emitReadings(reading.meterId);
    return id;
  }

  Future<void> updateReading(ReadingModel reading) async {
    final index = _readings.indexWhere((r) => r.id == reading.id);
    if (index == -1) return;
    _readings[index] = reading;
    await _saveReadings();
    _emitReadings(reading.meterId);
  }

  Future<void> deleteReading(String meterId, String readingId) async {
    _readings.removeWhere((r) => r.id == readingId && r.meterId == meterId);
    await _saveReadings();
    _emitReadings(meterId);
  }

  Future<List<ReadingModel>> getReadings(String meterId) async =>
      _readingsFor(meterId, newestFirst: false);

  Future<ReadingModel?> getLatestReading(String meterId) async {
    final list = _readingsFor(meterId, newestFirst: true);
    return list.isEmpty ? null : list.first;
  }

  Future<List<ReadingModel>> getReadingsInRange(
    String meterId,
    DateTime from,
    DateTime to,
  ) async {
    return _readings
        .where((r) =>
            r.meterId == meterId &&
            !r.readingDate.isBefore(from) &&
            !r.readingDate.isAfter(to))
        .toList()
      ..sort((a, b) => a.readingDate.compareTo(b.readingDate));
  }

  Future<bool> readingExistsForDate(String meterId, DateTime date) async {
    return _readings.any((r) =>
        r.meterId == meterId &&
        r.readingDate.year == date.year &&
        r.readingDate.month == date.month &&
        r.readingDate.day == date.day);
  }

  Future<String> saveBill(BillModel bill) async {
    final id = _id('bill');
    _bills.add(BillModel(
      id: id,
      meterId: bill.meterId,
      readingId: bill.readingId,
      unitsConsumed: bill.unitsConsumed,
      energyCharge: bill.energyCharge,
      fixedCharge: bill.fixedCharge,
      fpaAmount: bill.fpaAmount,
      qtaAmount: bill.qtaAmount,
      gstAmount: bill.gstAmount,
      totalEstimatedBill: bill.totalEstimatedBill,
      billingCycleStart: bill.billingCycleStart,
      billingCycleEnd: bill.billingCycleEnd,
      tierAtTimeOfBill: bill.tierAtTimeOfBill,
      discoAtTimeOfBill: bill.discoAtTimeOfBill,
      createdAt: bill.createdAt,
      slabBreakdown: bill.slabBreakdown,
    ));
    await _saveBills();
    _emitBills(bill.meterId);
    return id;
  }

  Future<void> deleteBill(String meterId, String billId) async {
    _bills.removeWhere((b) => b.id == billId && b.meterId == meterId);
    await _saveBills();
    _emitBills(meterId);
  }

  Future<List<BillModel>> getBills(String meterId) async => _billsFor(meterId);

  Future<List<BillModel>> getBillsForYear(String meterId, int year) async {
    return _bills
        .where((b) => b.meterId == meterId && b.billingCycleStart.year == year)
        .toList()
      ..sort((a, b) => a.billingCycleStart.compareTo(b.billingCycleStart));
  }

  Future<void> createAlert(AlertModel alert) async {
    _alerts.add(AlertModel(
      id: alert.id.isEmpty ? _id('alert') : alert.id,
      meterId: alert.meterId,
      alertType: alert.alertType,
      title: alert.title,
      message: alert.message,
      triggeredAt: alert.triggeredAt,
      isRead: alert.isRead,
    ));
    await _saveAlerts();
    _emitAlerts();
  }

  Future<void> markRead(String alertId) async {
    final index = _alerts.indexWhere((a) => a.id == alertId);
    if (index == -1) return;
    _alerts[index] = _alerts[index].copyWith(isRead: true);
    await _saveAlerts();
    _emitAlerts();
  }

  Future<void> markAllRead() async {
    for (var i = 0; i < _alerts.length; i++) {
      _alerts[i] = _alerts[i].copyWith(isRead: true);
    }
    await _saveAlerts();
    _emitAlerts();
  }

  Future<void> deleteAlert(String alertId) async {
    _alerts.removeWhere((a) => a.id == alertId);
    await _saveAlerts();
    _emitAlerts();
  }

  void _load() {
    _meters
      ..clear()
      ..addAll(_decodeList(_prefs.getString(_metersKey), _meterFromJson));
    _readings
      ..clear()
      ..addAll(_decodeList(_prefs.getString(_readingsKey), _readingFromJson));
    _bills
      ..clear()
      ..addAll(_decodeList(_prefs.getString(_billsKey), _billFromJson));
    _alerts
      ..clear()
      ..addAll(_decodeList(_prefs.getString(_alertsKey), _alertFromJson));
  }

  Future<void> _saveMeters() => _prefs.setString(
      _metersKey, jsonEncode(_meters.map(_meterToJson).toList()));
  Future<void> _saveReadings() => _prefs.setString(
      _readingsKey, jsonEncode(_readings.map(_readingToJson).toList()));
  Future<void> _saveBills() => _prefs.setString(
      _billsKey, jsonEncode(_bills.map(_billToJson).toList()));
  Future<void> _saveAlerts() => _prefs.setString(
      _alertsKey, jsonEncode(_alerts.map(_alertToJson).toList()));

  List<MeterModel> _visibleMeters({required bool includeArchived}) {
    final list = includeArchived
        ? List<MeterModel>.from(_meters)
        : _meters.where((m) => !m.isArchived).toList();
    list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return list;
  }

  List<ReadingModel> _readingsFor(String meterId, {required bool newestFirst}) {
    final list = _readings.where((r) => r.meterId == meterId).toList();
    list.sort((a, b) => newestFirst
        ? b.readingDate.compareTo(a.readingDate)
        : a.readingDate.compareTo(b.readingDate));
    return list;
  }

  List<BillModel> _billsFor(String meterId) {
    final list = _bills.where((b) => b.meterId == meterId).toList();
    list.sort((a, b) => b.billingCycleStart.compareTo(a.billingCycleStart));
    return list;
  }

  List<AlertModel> _alertsSorted() {
    final list = List<AlertModel>.from(_alerts);
    list.sort((a, b) => b.triggeredAt.compareTo(a.triggeredAt));
    return list;
  }

  void _emitAll() {
    _emitMeters();
    for (final meter in _meters) {
      _emitReadings(meter.id);
      _emitBills(meter.id);
    }
    _emitAlerts();
  }

  void _emitMeters() => _metersController.add(_visibleMeters(includeArchived: true));

  void _emitReadings(String meterId) =>
      _readingController(meterId).add(_readingsFor(meterId, newestFirst: true));

  void _emitBills(String meterId) =>
      _billController(meterId).add(_billsFor(meterId));

  void _emitAlerts() {
    _alertsController.add(_alertsSorted());
    _unreadCountController.add(_alerts.where((a) => !a.isRead).length);
  }

  StreamController<List<ReadingModel>> _readingController(String meterId) =>
      _readingControllers.putIfAbsent(
        meterId,
        () => StreamController<List<ReadingModel>>.broadcast(),
      );

  StreamController<List<BillModel>> _billController(String meterId) =>
      _billControllers.putIfAbsent(
        meterId,
        () => StreamController<List<BillModel>>.broadcast(),
      );

  String _id(String prefix) =>
      '${prefix}_${DateTime.now().microsecondsSinceEpoch}_${_meters.length + _readings.length + _bills.length + _alerts.length}';

  static List<T> _decodeList<T>(String? raw, T Function(Map<String, dynamic>) parse) {
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => parse(Map<String, dynamic>.from(item as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static MeterModel _meterFromJson(Map<String, dynamic> json) => MeterModel(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'Meter',
        type: json['type'] as String? ?? 'home',
        icon: json['icon'] as String? ?? 'home',
        color: json['color'] as String? ?? '#F5A623',
        disco: json['disco'] as String? ?? 'LESCO',
        tariffCategory: json['tariffCategory'] as String? ?? 'protected',
        billingCycleStartDay: json['billingCycleStartDay'] as int? ?? 1,
        createdAt: _date(json['createdAt']) ?? DateTime.now(),
        isArchived: json['isArchived'] as bool? ?? false,
        customerId: json['customerId'] as String?,
        address: json['address'] as String?,
      );

  static Map<String, dynamic> _meterToJson(MeterModel meter) => {
        'id': meter.id,
        'name': meter.name,
        'type': meter.type,
        'icon': meter.icon,
        'color': meter.color,
        'disco': meter.disco,
        'tariffCategory': meter.tariffCategory,
        'billingCycleStartDay': meter.billingCycleStartDay,
        'createdAt': meter.createdAt.toIso8601String(),
        'isArchived': meter.isArchived,
        'customerId': meter.customerId,
        'address': meter.address,
      };

  static ReadingModel _readingFromJson(Map<String, dynamic> json) => ReadingModel(
        id: json['id'] as String? ?? '',
        meterId: json['meterId'] as String? ?? '',
        readingValue: (json['readingValue'] as num?)?.toDouble() ?? 0,
        readingDate: _date(json['readingDate']) ?? DateTime.now(),
        unitsConsumed: (json['unitsConsumed'] as num?)?.toDouble(),
        isManualEntry: json['isManualEntry'] as bool? ?? true,
        isMeterReplacement: json['isMeterReplacement'] as bool? ?? false,
        createdAt: _date(json['createdAt']) ?? DateTime.now(),
        notes: json['notes'] as String?,
      );

  static Map<String, dynamic> _readingToJson(ReadingModel reading) => {
        'id': reading.id,
        'meterId': reading.meterId,
        'readingValue': reading.readingValue,
        'readingDate': reading.readingDate.toIso8601String(),
        'unitsConsumed': reading.unitsConsumed,
        'isManualEntry': reading.isManualEntry,
        'isMeterReplacement': reading.isMeterReplacement,
        'createdAt': reading.createdAt.toIso8601String(),
        'notes': reading.notes,
      };

  static BillModel _billFromJson(Map<String, dynamic> json) => BillModel(
        id: json['id'] as String? ?? '',
        meterId: json['meterId'] as String? ?? '',
        readingId: json['readingId'] as String?,
        unitsConsumed: (json['unitsConsumed'] as num?)?.toDouble() ?? 0,
        energyCharge: (json['energyCharge'] as num?)?.toDouble() ?? 0,
        fixedCharge: (json['fixedCharge'] as num?)?.toDouble() ?? 0,
        fpaAmount: (json['fpaAmount'] as num?)?.toDouble() ?? 0,
        qtaAmount: (json['qtaAmount'] as num?)?.toDouble() ?? 0,
        gstAmount: (json['gstAmount'] as num?)?.toDouble() ?? 0,
        totalEstimatedBill:
            (json['totalEstimatedBill'] as num?)?.toDouble() ?? 0,
        billingCycleStart: _date(json['billingCycleStart']) ?? DateTime.now(),
        billingCycleEnd: _date(json['billingCycleEnd']) ?? DateTime.now(),
        tierAtTimeOfBill: json['tierAtTimeOfBill'] as String? ?? 'protected',
        discoAtTimeOfBill: json['discoAtTimeOfBill'] as String? ?? 'LESCO',
        createdAt: _date(json['createdAt']) ?? DateTime.now(),
        slabBreakdown: (json['slabBreakdown'] as List<dynamic>?)
                ?.map((item) => Map<String, dynamic>.from(item as Map))
                .toList() ??
            const [],
      );

  static Map<String, dynamic> _billToJson(BillModel bill) => {
        'id': bill.id,
        'meterId': bill.meterId,
        'readingId': bill.readingId,
        'unitsConsumed': bill.unitsConsumed,
        'energyCharge': bill.energyCharge,
        'fixedCharge': bill.fixedCharge,
        'fpaAmount': bill.fpaAmount,
        'qtaAmount': bill.qtaAmount,
        'gstAmount': bill.gstAmount,
        'totalEstimatedBill': bill.totalEstimatedBill,
        'billingCycleStart': bill.billingCycleStart.toIso8601String(),
        'billingCycleEnd': bill.billingCycleEnd.toIso8601String(),
        'tierAtTimeOfBill': bill.tierAtTimeOfBill,
        'discoAtTimeOfBill': bill.discoAtTimeOfBill,
        'createdAt': bill.createdAt.toIso8601String(),
        'slabBreakdown': bill.slabBreakdown,
      };

  static AlertModel _alertFromJson(Map<String, dynamic> json) => AlertModel(
        id: json['id'] as String? ?? '',
        meterId: json['meterId'] as String? ?? '',
        alertType: json['alertType'] as String? ?? 'info',
        title: json['title'] as String? ?? '',
        message: json['message'] as String? ?? '',
        triggeredAt: _date(json['triggeredAt']) ?? DateTime.now(),
        isRead: json['isRead'] as bool? ?? false,
      );

  static Map<String, dynamic> _alertToJson(AlertModel alert) => {
        'id': alert.id,
        'meterId': alert.meterId,
        'alertType': alert.alertType,
        'title': alert.title,
        'message': alert.message,
        'triggeredAt': alert.triggeredAt.toIso8601String(),
        'isRead': alert.isRead,
      };

  static DateTime? _date(Object? value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}

class LocalMeterRepository extends MeterRepository {
  LocalMeterRepository(this._store) : super.local();

  final LocalDataStore _store;

  @override
  Stream<List<MeterModel>> watchMeters() => _store.watchMeters();

  @override
  Stream<List<MeterModel>> watchAllMeters() =>
      _store.watchMeters(includeArchived: true);

  @override
  Future<MeterModel?> getMeter(String meterId) => _store.getMeter(meterId);

  @override
  Future<String> addMeter(MeterModel meter) => _store.addMeter(meter);

  @override
  Future<void> updateMeter(MeterModel meter) => _store.updateMeter(meter);

  @override
  Future<void> archiveMeter(String meterId) => _store.archiveMeter(meterId);

  @override
  Future<void> restoreMeter(String meterId) => _store.restoreMeter(meterId);

  @override
  Future<void> deleteMeter(String meterId) => _store.deleteMeter(meterId);
}

class LocalReadingRepository extends ReadingRepository {
  LocalReadingRepository(this._store) : super.local();

  final LocalDataStore _store;

  @override
  Stream<List<ReadingModel>> watchReadings(String meterId) =>
      _store.watchReadings(meterId);

  @override
  Future<List<ReadingModel>> getReadings(String meterId) =>
      _store.getReadings(meterId);

  @override
  Future<ReadingModel?> getLatestReading(String meterId) =>
      _store.getLatestReading(meterId);

  @override
  Future<List<ReadingModel>> getReadingsInRange(
    String meterId,
    DateTime from,
    DateTime to,
  ) =>
      _store.getReadingsInRange(meterId, from, to);

  @override
  Future<String> addReading(ReadingModel reading) => _store.addReading(reading);

  @override
  Future<void> updateReading(ReadingModel reading) =>
      _store.updateReading(reading);

  @override
  Future<void> deleteReading(String meterId, String readingId) =>
      _store.deleteReading(meterId, readingId);

  @override
  Future<bool> readingExistsForDate(String meterId, DateTime date) =>
      _store.readingExistsForDate(meterId, date);
}

class LocalBillRepository extends BillRepository {
  LocalBillRepository(this._store) : super.local();

  final LocalDataStore _store;

  @override
  Stream<List<BillModel>> watchBills(String meterId) => _store.watchBills(meterId);

  @override
  Future<List<BillModel>> getBills(String meterId) => _store.getBills(meterId);

  @override
  Future<String> saveBill(BillModel bill) => _store.saveBill(bill);

  @override
  Future<void> deleteBill(String meterId, String billId) =>
      _store.deleteBill(meterId, billId);

  @override
  Future<List<BillModel>> getBillsForYear(String meterId, int year) =>
      _store.getBillsForYear(meterId, year);
}

class LocalAlertRepository extends AlertRepository {
  LocalAlertRepository(this._store) : super.local();

  final LocalDataStore _store;

  @override
  Stream<List<AlertModel>> watchAlerts() => _store.watchAlerts();

  @override
  Stream<int> watchUnreadCount() => _store.watchUnreadCount();

  @override
  Future<void> createAlert(AlertModel alert) => _store.createAlert(alert);

  @override
  Future<void> markRead(String alertId) => _store.markRead(alertId);

  @override
  Future<void> markAllRead() => _store.markAllRead();

  @override
  Future<void> deleteAlert(String alertId) => _store.deleteAlert(alertId);
}
