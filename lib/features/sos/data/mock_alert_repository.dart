import 'dart:async';

import '../../contacts/domain/guardian.dart';
import '../domain/sos_alert.dart';
import '../domain/sos_services.dart';

/// In-memory [AlertRepository] so the app runs without Firebase.
///
/// TODO(firebase): replace with FirestoreAlertRepository once cloud_firestore
/// is added. Each method maps to one Firestore call on `alerts/{id}`:
///   create         -> collection('alerts').add({userId, userName, time:
///                     FieldValue.serverTimestamp(), lat, lng, status:
///                     'sending', acknowledgedBy: [], deliveries: [...]})
///   setStatus      -> doc(id).update({status})
///   updateLocation -> doc(id).update({lat, lng, accuracy, locationUpdatedAt})
///   resolve        -> doc(id).update({status: 'resolved', resolvedAt})
///   acknowledge    -> doc(id).update({acknowledgedBy:
///                     FieldValue.arrayUnion([guardianUid])})
///   get            -> doc(id).get()
///   watch*         -> doc(id).snapshots() / where('userId', ...).snapshots()
/// Security rules: only the owner writes status/location; only their
/// guardians read the alert and add themselves to acknowledgedBy.
class MockAlertRepository implements AlertRepository {
  MockAlertRepository({bool seed = true, DateTime Function()? clock})
    : _now = clock ?? DateTime.now {
    if (seed) _seed();
  }

  final DateTime Function() _now;
  final Map<String, SosAlert> _alerts = {};
  final _changes = StreamController<void>.broadcast();
  int _nextId = 1;

  static const String demoUserId = 'misbah';
  static const String demoUserName = 'Misbah Hamid';

  /// Alert used by the guardian demo (28): sent two minutes before start.
  static const String demoActiveId = 'demo-active';

  static final LocationFix mallRoad = LocationFix(
    lat: 31.5580,
    lng: 74.3270,
    accuracy: 10,
    time: DateTime(2026, 11, 14, 10, 15),
    placeName: 'Near Mall Road, Lahore',
  );

  void _seed() {
    const family = [
      GuardianDelivery(name: 'Abbu', phone: '', state: DeliveryState.seen),
      GuardianDelivery(name: 'Ammi', phone: '', state: DeliveryState.sms),
      GuardianDelivery(name: 'Bhai', phone: '', state: DeliveryState.push),
    ];
    for (final (id, time) in [
      ('past-1', DateTime(2026, 11, 14, 10, 15)),
      ('past-2', DateTime(2026, 11, 10, 20, 30)),
    ]) {
      _alerts[id] = SosAlert(
        id: id,
        userId: demoUserId,
        userName: demoUserName,
        time: time,
        status: AlertStatus.resolved,
        location: mallRoad,
        deliveries: family,
        contactsCount: 3,
      );
    }
    final start = _now().subtract(const Duration(minutes: 2));
    _alerts[demoActiveId] = SosAlert(
      id: demoActiveId,
      userId: demoUserId,
      userName: demoUserName,
      time: start,
      status: AlertStatus.sent,
      location: mallRoad,
      locationUpdatedAt: start,
      deliveries: const [
        GuardianDelivery(name: 'Abbu', phone: '', state: DeliveryState.push),
        GuardianDelivery(name: 'Ammi', phone: '', state: DeliveryState.sms),
      ],
      contactsCount: 2,
    );
  }

  SosAlert? byId(String id) => _alerts[id];

  void _put(SosAlert alert) {
    _alerts[alert.id] = alert;
    _changes.add(null);
  }

  void _update(String id, SosAlert Function(SosAlert) change) {
    final alert = _alerts[id];
    if (alert != null) _put(change(alert));
  }

  /// Called by the mock server ([MockNotificationService]).
  void setDelivery(String id, String guardian, DeliveryState state) => _update(
    id,
    (a) => a.copyWith(
      deliveries: [
        for (final d in a.deliveries)
          d.name == guardian ? d.withState(state) : d,
      ],
    ),
  );

  @override
  Future<SosAlert> create({
    required String userId,
    required String userName,
    required List<Guardian> guardians,
    LocationFix? location,
  }) async {
    final now = _now();
    final alert = SosAlert(
      id: 'alert-${_nextId++}',
      userId: userId,
      userName: userName,
      time: now,
      status: AlertStatus.sending,
      location: location,
      locationUpdatedAt: location == null ? null : now,
      deliveries: [
        for (final g in guardians)
          GuardianDelivery(name: g.name, phone: g.phone),
      ],
      contactsCount: guardians.length,
    );
    _put(alert);
    return alert;
  }

  @override
  Future<void> setStatus(String alertId, AlertStatus status) async =>
      _update(alertId, (a) => a.copyWith(status: status));

  @override
  Future<void> updateLocation(String alertId, LocationFix fix) async => _update(
    alertId,
    (a) => a.copyWith(location: fix, locationUpdatedAt: fix.time),
  );

  @override
  Future<void> resolve(String alertId) =>
      setStatus(alertId, AlertStatus.resolved);

  @override
  Future<void> acknowledge(String alertId, String guardianName) async =>
      _update(
        alertId,
        (a) => a.copyWith(
          acknowledgedBy: {...a.acknowledgedBy, guardianName}.toList(),
          deliveries: [
            for (final d in a.deliveries)
              d.name == guardianName ? d.withState(DeliveryState.onTheWay) : d,
          ],
        ),
      );

  Stream<T> _watch<T>(T Function() read) => Stream.multi((controller) {
    controller.add(read());
    final sub = _changes.stream.listen((_) => controller.add(read()));
    controller.onCancel = sub.cancel;
  });

  List<SosAlert> _newestFirst(bool Function(SosAlert) test) =>
      _alerts.values.where(test).toList()
        ..sort((a, b) => b.time.compareTo(a.time));

  @override
  Future<SosAlert?> get(String alertId) async => _alerts[alertId];

  @override
  Stream<SosAlert> watch(String alertId) => _watch(() => _alerts[alertId]!);

  @override
  Stream<List<SosAlert>> watchForUser(String userId) =>
      _watch(() => _newestFirst((a) => a.userId == userId));

  /// Demo: every guardian looks after the demo user.
  @override
  Stream<List<SosAlert>> watchForGuardian(String guardianName) =>
      _watch(() => _newestFirst((a) => a.userId == demoUserId));

  void dispose() => _changes.close();
}
