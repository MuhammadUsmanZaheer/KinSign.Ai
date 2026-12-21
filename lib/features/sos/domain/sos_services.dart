import '../../contacts/domain/guardian.dart';
import 'sos_alert.dart';

// The SOS feature only talks to these interfaces. Each has a mock in
// lib/features/sos/data/ so the app runs without Firebase or a backend; the
// providers in sos_providers.dart choose which version is used.
//
// SOS never depends on the sign-language AI or the camera: nothing in
// lib/features/sos imports lib/features/translate (a test checks this).

/// Whether the app may read the location.
enum LocationAccess {
  granted,
  denied,
  deniedForever,

  /// Location (GPS) is switched off in the phone's settings.
  serviceOff;

  bool get isGranted => this == granted;

  String get problem => switch (this) {
    granted => '',
    denied || deniedForever => 'Location permission is off',
    serviceOff => 'Location is turned off on this phone',
  };
}

abstract interface class LocationService {
  Future<LocationAccess> access();

  /// Shows the system permission dialog. Only call it after explaining why.
  Future<LocationAccess> requestAccess();

  /// One reading, or null if there is none within a few seconds.
  Future<LocationFix?> currentFix();

  /// Opens the app's settings (permission) or the location settings (GPS off).
  Future<void> openSettings(LocationAccess access);
}

/// Stores alerts. Real version: Firestore collection `alerts`.
abstract interface class AlertRepository {
  Future<SosAlert> create({
    required String userId,
    required String userName,
    required List<Guardian> guardians,
    LocationFix? location,
  });

  Future<void> setStatus(String alertId, AlertStatus status);
  Future<void> updateLocation(String alertId, LocationFix fix);

  /// "I'm Safe": status -> resolved.
  Future<void> resolve(String alertId);

  /// Guardian tapped "I'm on my way".
  Future<void> acknowledge(String alertId, String guardianName);

  Future<SosAlert?> get(String alertId);
  Stream<SosAlert> watch(String alertId);

  /// The user's own alerts, newest first.
  Stream<List<SosAlert>> watchForUser(String userId);

  /// Alerts from the people this guardian looks after, newest first.
  Stream<List<SosAlert>> watchForGuardian(String guardianName);
}

/// Alerts guardians by push. Pushing to other users happens on the server,
/// never from the app: the app only asks the server to do it.
abstract interface class NotificationService {
  /// Asks the server to push [alert] to its guardians. The server sends an
  /// SMS to anyone whose push is not delivered within 10 seconds, or to
  /// everyone straight away when [push] is false.
  /// Throws if the server cannot be reached.
  Future<void> sendSos(SosAlert alert, {bool push = true});

  /// Asks for notification permission (Android 13+) and registers this
  /// phone's push token, so a guardian can receive alerts.
  Future<void> registerDevice(String userId);
}

/// SMS backup. Only the server sends SMS, through the SMS gateway (Twilio or
/// a local provider). The app never sends SMS and has no SMS permission.
abstract interface class SmsService {
  /// Server side: text [to] about [alert]. Returns false if it failed.
  Future<bool> sendFallback(SosAlert alert, GuardianDelivery to);
}

/// The Guardian PIN that cancels an active SOS.
abstract interface class PinStore {
  Future<bool> hasPin();
  Future<void> save(String pin);
  Future<bool> verify(String pin);
}

/// Opens the phone dialer. It never places a call by itself.
abstract interface class Dialer {
  Future<bool> dial(String number);
}

/// Vibration patterns, so status is felt as well as read.
abstract interface class SosHaptics {
  /// Once per countdown second.
  Future<void> tick();
  Future<void> sent();
  Future<void> failed();
  Future<void> cancelled();
}
