import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vibration/vibration.dart';

import '../domain/sos_alert.dart';
import '../domain/sos_services.dart';
import 'mock_sos_services.dart';

/// Settings read from .env at build time:
///   flutter run --dart-define-from-file=.env
/// See .env.example. None of these are secrets: the Twilio and Firebase
/// server keys live only on the server.
abstract final class SosConfig {
  /// e.g. https://kinsign-backend.example.com. Empty = mock server.
  static const String backendUrl = String.fromEnvironment('SOS_BACKEND_URL');

  /// true = fake GPS near Mall Road (emulators, demos).
  static const bool mockLocation = bool.fromEnvironment('SOS_MOCK_LOCATION');

  static bool get hasBackend => backendUrl.isNotEmpty;
}

/// Real GPS through geolocator; permissions through permission_handler.
class GeolocatorLocationService implements LocationService {
  static LocationAccess _map(LocationPermission p) => switch (p) {
    LocationPermission.always ||
    LocationPermission.whileInUse => LocationAccess.granted,
    LocationPermission.deniedForever => LocationAccess.deniedForever,
    _ => LocationAccess.denied,
  };

  @override
  Future<LocationAccess> access() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationAccess.serviceOff;
    }
    return _map(await Geolocator.checkPermission());
  }

  @override
  Future<LocationAccess> requestAccess() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationAccess.serviceOff;
    }
    return _map(await Geolocator.requestPermission());
  }

  @override
  Future<LocationFix?> currentFix() async {
    if (!(await access()).isGranted) return null;
    Position? p;
    try {
      p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );
    } on Exception {
      p = await Geolocator.getLastKnownPosition();
    }
    if (p == null) return null;
    // TODO(geocoding): turn lat/lng into a place name ("Near Mall Road,
    // Lahore") on the server, so the phone needs no extra API.
    return LocationFix(
      lat: p.latitude,
      lng: p.longitude,
      accuracy: p.accuracy,
      time: DateTime.now(),
    );
  }

  @override
  Future<void> openSettings(LocationAccess access) async {
    if (access == LocationAccess.serviceOff) {
      await Geolocator.openLocationSettings();
    } else {
      await openAppSettings();
    }
  }
}

/// Asks our backend to alert the guardians. The backend sends the FCM push
/// and, after 10 s without delivery, the SMS.
///
/// Endpoint (Flask): POST {SOS_BACKEND_URL}/api/sos/alerts/{alertId}/notify
///   body: {"alertId": "...", "push": true}
///   200 = accepted. The backend then updates alerts/{id}.deliveries.
class BackendNotificationService implements NotificationService {
  BackendNotificationService(this.baseUrl);

  final String baseUrl;

  @override
  Future<void> sendSos(SosAlert alert, {bool push = true}) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final request = await client.postUrl(
        Uri.parse('$baseUrl/api/sos/alerts/${alert.id}/notify'),
      );
      request.headers.contentType = ContentType.json;
      // TODO(firebase): add "Authorization: Bearer <Firebase ID token>" so the
      // backend knows who is asking (FirebaseAuth.instance.currentUser
      // .getIdToken()).
      request.write(jsonEncode({'alertId': alert.id, 'push': push}));
      final response = await request.close().timeout(
        const Duration(seconds: 10),
      );
      await response.drain<void>();
      if (response.statusCode != 200) {
        throw SosServerException('Server error ${response.statusCode}');
      }
    } on SosServerException {
      rethrow;
    } on Exception {
      throw const SosServerException('The SOS server could not be reached.');
    } finally {
      client.close();
    }
  }

  @override
  Future<void> registerDevice(String userId) async {
    await Permission.notification.request();
    // TODO(firebase): once firebase_messaging is added:
    //   final token = await FirebaseMessaging.instance.getToken();
    //   POST {SOS_BACKEND_URL}/api/devices {"userId": userId, "token": token}
  }
}

/// Stores the Guardian PIN in the Android Keystore (flutter_secure_storage).
class SecurePinStore implements PinStore {
  static const _key = 'sos_guardian_pin';
  final _storage = const FlutterSecureStorage();

  @override
  Future<bool> hasPin() async => (await _storage.read(key: _key)) != null;

  @override
  Future<void> save(String pin) => _storage.write(key: _key, value: pin);

  @override
  Future<bool> verify(String pin) async =>
      (await _storage.read(key: _key)) == pin;
}

/// Opens the dialer with the number filled in (tel:1122). The user presses
/// Call; the app never calls by itself and has no CALL_PHONE permission.
class UrlLauncherDialer implements Dialer {
  @override
  Future<bool> dial(String number) =>
      launchUrl(Uri(scheme: 'tel', path: number));
}

class VibrationHaptics implements SosHaptics {
  Future<void> _vibrate(List<int> pattern) async {
    try {
      if (await Vibration.hasVibrator()) {
        await Vibration.vibrate(pattern: pattern);
        return;
      }
    } on Exception {
      // Fall back to the system haptic below.
    }
    await HapticFeedback.heavyImpact();
  }

  @override
  Future<void> tick() => _vibrate([0, 120]);
  @override
  Future<void> sent() => _vibrate([0, 500, 200, 500]);
  @override
  Future<void> failed() => _vibrate([0, 150, 100, 150, 100, 150, 100, 150]);
  @override
  Future<void> cancelled() => _vibrate([0, 80, 120, 80]);
}
