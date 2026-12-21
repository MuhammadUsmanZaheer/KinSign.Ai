import 'dart:async';

import '../domain/sos_alert.dart';
import '../domain/sos_services.dart';
import 'mock_alert_repository.dart';

/// Pretends to be the server, so the whole SOS flow runs offline:
/// the first guardian gets the push and sees it; the others get no push and
/// receive the SMS backup after [smsAfter] (10 s, like the real server).
///
/// Swap for [BackendNotificationService] by setting SOS_BACKEND_URL in .env.
class MockNotificationService implements NotificationService {
  MockNotificationService({
    required this.alerts,
    required this.sms,
    this.networkDelay = const Duration(milliseconds: 600),
    this.pushAfter = const Duration(seconds: 2),
    this.seenAfter = const Duration(seconds: 5),
    this.smsAfter = const Duration(seconds: 10),
  });

  final MockAlertRepository alerts;
  final SmsService sms;
  final Duration networkDelay;
  final Duration pushAfter;
  final Duration seenAfter;
  final Duration smsAfter;

  /// Tests: make the next [sendSos] fail as if the server were down.
  bool failNext = false;
  final List<Timer> _timers = [];

  void _after(Duration delay, void Function() action) =>
      _timers.add(Timer(delay, action));

  DeliveryState? _state(String id, String name) {
    final alert = alerts.byId(id);
    if (alert == null) return null;
    for (final d in alert.deliveries) {
      if (d.name == name) return d.state;
    }
    return null;
  }

  @override
  Future<void> sendSos(SosAlert alert, {bool push = true}) async {
    await Future<void>.delayed(networkDelay);
    if (failNext) {
      failNext = false;
      throw const SosServerException('The SOS server could not be reached.');
    }
    for (final (i, d) in alert.deliveries.indexed) {
      if (push && i == 0) {
        _after(pushAfter, () {
          if (_state(alert.id, d.name) == DeliveryState.pending) {
            alerts.setDelivery(alert.id, d.name, DeliveryState.push);
          }
        });
        _after(seenAfter, () {
          if (_state(alert.id, d.name) == DeliveryState.push) {
            alerts.setDelivery(alert.id, d.name, DeliveryState.seen);
          }
        });
      } else {
        // No push delivered in time (or push is off): SMS backup.
        _after(push ? smsAfter : Duration.zero, () async {
          final current = alerts.byId(alert.id);
          if (current == null || !current.isActive) return;
          if (_state(alert.id, d.name) != DeliveryState.pending) return;
          final ok = await sms.sendFallback(current, d);
          alerts.setDelivery(
            alert.id,
            d.name,
            ok ? DeliveryState.sms : DeliveryState.failed,
          );
        });
      }
    }
  }

  @override
  Future<void> registerDevice(String userId) async {}

  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
  }
}

/// Records the SMS the server would send. Nothing leaves the phone.
class MockSmsService implements SmsService {
  final List<String> sent = [];

  @override
  Future<bool> sendFallback(SosAlert alert, GuardianDelivery to) async {
    sent.add(to.name);
    return true;
  }
}

class SosServerException implements Exception {
  const SosServerException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Fake GPS near Mall Road, Lahore. Use it with
/// `--dart-define=SOS_MOCK_LOCATION=true`, and in tests.
class MockLocationService implements LocationService {
  MockLocationService({this.state = LocationAccess.granted, this.onRequest});

  LocationAccess state;

  /// What the permission dialog answers. Defaults to granting it.
  final LocationAccess? onRequest;
  int requests = 0;
  int fixes = 0;
  int settingsOpened = 0;

  @override
  Future<LocationAccess> access() async => state;

  @override
  Future<LocationAccess> requestAccess() async {
    requests++;
    if (state != LocationAccess.serviceOff) {
      state = onRequest ?? LocationAccess.granted;
    }
    return state;
  }

  @override
  Future<LocationFix?> currentFix() async {
    if (!state.isGranted) return null;
    final step = fixes++ * 0.0002;
    return LocationFix(
      lat: MockAlertRepository.mallRoad.lat + step,
      lng: MockAlertRepository.mallRoad.lng - step,
      accuracy: 10,
      time: DateTime.now(),
      placeName: MockAlertRepository.mallRoad.placeName,
    );
  }

  @override
  Future<void> openSettings(LocationAccess access) async => settingsOpened++;
}

/// Keeps the PIN in memory (tests). The app uses [SecurePinStore].
class MemoryPinStore implements PinStore {
  MemoryPinStore([this._pin]);
  String? _pin;

  @override
  Future<bool> hasPin() async => _pin != null;

  @override
  Future<void> save(String pin) async => _pin = pin;

  @override
  Future<bool> verify(String pin) async => _pin == pin;
}

/// Records numbers instead of opening the dialer (tests).
class RecordingDialer implements Dialer {
  final List<String> dialled = [];

  @override
  Future<bool> dial(String number) async {
    dialled.add(number);
    return true;
  }
}

/// Records vibration patterns (tests).
class RecordingHaptics implements SosHaptics {
  final List<String> events = [];

  @override
  Future<void> tick() async => events.add('tick');
  @override
  Future<void> sent() async => events.add('sent');
  @override
  Future<void> failed() async => events.add('failed');
  @override
  Future<void> cancelled() async => events.add('cancelled');
}
