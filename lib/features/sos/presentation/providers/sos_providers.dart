import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/session_provider.dart';
import '../../../contacts/data/mock_contacts_repository.dart';
import '../../../contacts/domain/contacts_repository.dart';
import '../../../contacts/domain/guardian.dart';
import '../../data/device_sos_services.dart';
import '../../data/mock_alert_repository.dart';
import '../../data/mock_sos_services.dart';
import '../../domain/sos_alert.dart';
import '../../domain/sos_services.dart';
import '../../domain/sos_settings.dart';

// ---------------------------------------------------------------- services
// Mocks are used until Firebase and the backend exist (see .env.example).

/// The signed-in user (from the auth session; the demo user when signed out).
final currentUserProvider = Provider<({String id, String name})>((ref) {
  final user = ref.watch(sessionProvider);
  return (
    id: user?.id ?? MockAlertRepository.demoUserId,
    name: user?.name ?? MockAlertRepository.demoUserName,
  );
});

/// The signed-in guardian (28). TODO(auth): read it from FirebaseAuth.
final currentGuardianProvider = Provider<String>((ref) => 'Abbu');

final alertRepositoryProvider = Provider<AlertRepository>((ref) {
  final repo = MockAlertRepository();
  ref.onDispose(repo.dispose);
  return repo;
});

/// Server side in production; the app never sends SMS.
final smsServiceProvider = Provider<SmsService>((ref) => MockSmsService());

final notificationServiceProvider = Provider<NotificationService>((ref) {
  if (SosConfig.hasBackend) {
    return BackendNotificationService(SosConfig.backendUrl);
  }
  final service = MockNotificationService(
    alerts: ref.watch(alertRepositoryProvider) as MockAlertRepository,
    sms: ref.watch(smsServiceProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});

final locationServiceProvider = Provider<LocationService>(
  (ref) => SosConfig.mockLocation
      ? MockLocationService()
      : GeolocatorLocationService(),
);

final pinStoreProvider = Provider<PinStore>((ref) => SecurePinStore());
final dialerProvider = Provider<Dialer>((ref) => UrlLauncherDialer());
final sosHapticsProvider = Provider<SosHaptics>((ref) => VibrationHaptics());

final contactsRepositoryProvider = Provider<ContactsRepository>(
  (ref) => MockContactsRepository(),
);

// ------------------------------------------------------------------- state

final contactsProvider = NotifierProvider<ContactsNotifier, List<Guardian>>(
  ContactsNotifier.new,
);

class ContactsNotifier extends Notifier<List<Guardian>> {
  @override
  List<Guardian> build() => ref.read(contactsRepositoryProvider).load();

  Future<void> replace(List<Guardian> contacts) async {
    state = List.unmodifiable(contacts);
    await ref.read(contactsRepositoryProvider).save(state);
  }
}

/// TODO(firebase): persist in users/{uid}/settings/sos.
final sosSettingsProvider = NotifierProvider<SosSettingsNotifier, SosSettings>(
  SosSettingsNotifier.new,
);

class SosSettingsNotifier extends Notifier<SosSettings> {
  @override
  SosSettings build() => const SosSettings();

  void save(SosSettings settings) => state = settings;
}

/// Location permission, re-read with `ref.invalidate` after asking.
final locationAccessProvider = FutureProvider<LocationAccess>(
  (ref) => ref.watch(locationServiceProvider).access(),
);

final userAlertsProvider = StreamProvider<List<SosAlert>>(
  (ref) => ref
      .watch(alertRepositoryProvider)
      .watchForUser(ref.watch(currentUserProvider).id),
);

final guardianAlertsProvider = StreamProvider<List<SosAlert>>(
  (ref) => ref
      .watch(alertRepositoryProvider)
      .watchForGuardian(ref.watch(currentGuardianProvider)),
);

final alertProvider = StreamProvider.family<SosAlert, String>(
  (ref, id) => ref.watch(alertRepositoryProvider).watch(id),
);

// --------------------------------------------------------------- the alert

enum SosPhase { idle, countdown, sending, sent, failed }

class SosSession {
  const SosSession({
    this.phase = SosPhase.idle,
    this.secondsLeft = SosController.countdownSeconds,
    this.access,
    this.fix,
    this.locationChecked = false,
    this.alertId,
    this.contacts = 0,
    this.alertsContacts = true,
    this.error,
  });

  final SosPhase phase;
  final int secondsLeft;
  final LocationAccess? access;
  final LocationFix? fix;

  /// The location step on 26 is finished (with or without a fix).
  final bool locationChecked;
  final String? alertId;

  /// Contacts this alert goes to.
  final int contacts;

  /// "Send SOS Alert to Contacts" was on.
  final bool alertsContacts;
  final String? error;

  bool get isActive => phase != SosPhase.idle;

  SosSession copyWith({
    SosPhase? phase,
    int? secondsLeft,
    LocationAccess? access,
    LocationFix? fix,
    bool? locationChecked,
    String? alertId,
    String? error,
  }) => SosSession(
    phase: phase ?? this.phase,
    secondsLeft: secondsLeft ?? this.secondsLeft,
    access: access ?? this.access,
    fix: fix ?? this.fix,
    locationChecked: locationChecked ?? this.locationChecked,
    alertId: alertId ?? this.alertId,
    contacts: contacts,
    alertsContacts: alertsContacts,
    error: error,
  );
}

final sosControllerProvider = NotifierProvider<SosController, SosSession>(
  SosController.new,
);

/// Runs one SOS: 5-second countdown -> alert saved and sent -> location
/// shared every 15 s -> "I'm Safe". Uses no AI and no camera.
class SosController extends Notifier<SosSession> {
  static const int countdownSeconds = 5;
  static const Duration locationEvery = Duration(seconds: 15);

  Timer? _countdown;
  Timer? _sharing;
  Future<void>? _locating;

  /// Changes on every start/stop, so late async results are ignored.
  int _run = 0;

  @override
  SosSession build() {
    ref.onDispose(_stopTimers);
    return const SosSession();
  }

  SosHaptics get _haptics => ref.read(sosHapticsProvider);
  AlertRepository get _alerts => ref.read(alertRepositoryProvider);
  LocationService get _location => ref.read(locationServiceProvider);

  void _stopTimers() {
    _countdown?.cancel();
    _sharing?.cancel();
    _countdown = _sharing = null;
  }

  /// Swipe up on 21.
  void start() {
    if (state.isActive) return;
    final settings = ref.read(sosSettingsProvider);
    final run = ++_run;
    state = SosSession(
      phase: SosPhase.countdown,
      contacts: settings.sendToContacts ? ref.read(contactsProvider).length : 0,
      alertsContacts: settings.sendToContacts,
    );
    unawaited(_haptics.tick());
    _locating = _captureLocation(run);
    _countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      final left = state.secondsLeft - 1;
      if (left > 0) {
        state = state.copyWith(secondsLeft: left);
        unawaited(_haptics.tick());
      } else {
        timer.cancel();
        state = state.copyWith(secondsLeft: 0);
        unawaited(_send(run));
      }
    });
  }

  Future<void> _captureLocation(int run) async {
    var access = LocationAccess.denied;
    LocationFix? fix;
    try {
      access = await _location.access();
      if (access.isGranted) {
        fix = await _location.currentFix().timeout(
          const Duration(seconds: 8),
          onTimeout: () => null,
        );
      }
    } on Exception {
      // No location: the alert is still sent.
    }
    if (run != _run) return;
    state = state.copyWith(access: access, fix: fix, locationChecked: true);
  }

  /// Cancel during the countdown. Returns false once the alert is going out.
  bool cancel() {
    if (state.phase != SosPhase.countdown) return false;
    _run++;
    _stopTimers();
    state = const SosSession();
    unawaited(_haptics.cancelled());
    return true;
  }

  /// Retry after the server could not be reached.
  Future<void> retry() async {
    if (state.phase == SosPhase.failed) await _send(_run);
  }

  Future<void> _send(int run) async {
    state = state.copyWith(phase: SosPhase.sending, alertId: state.alertId);
    // Wait a little for the location, but never hold the alert back for it.
    await _locating?.timeout(const Duration(seconds: 3), onTimeout: () {});
    if (run != _run) return;
    if (!state.locationChecked) {
      state = state.copyWith(locationChecked: true);
    }

    final settings = ref.read(sosSettingsProvider);
    final contacts = state.alertsContacts
        ? ref.read(contactsProvider)
        : const <Guardian>[];
    final user = ref.read(currentUserProvider);
    String? id = state.alertId;
    try {
      if (id == null) {
        final alert = await _alerts.create(
          userId: user.id,
          userName: user.name,
          guardians: contacts,
          location: state.fix,
        );
        id = alert.id;
        if (run != _run) return;
        state = state.copyWith(alertId: id);
        if (contacts.isNotEmpty) {
          await ref
              .read(notificationServiceProvider)
              .sendSos(alert, push: settings.guardianApp);
        }
      } else if (contacts.isNotEmpty) {
        final alert = await _alerts.get(id);
        if (alert != null) {
          await ref
              .read(notificationServiceProvider)
              .sendSos(alert, push: settings.guardianApp);
        }
      }
      if (run != _run) return;
      await _alerts.setStatus(id, AlertStatus.sent);
      state = state.copyWith(phase: SosPhase.sent);
      unawaited(_haptics.sent());
      if (settings.offerDialer) {
        unawaited(ref.read(dialerProvider).dial(settings.rescue.number));
      }
    } on Exception catch (e) {
      if (run != _run) return;
      if (id != null) await _alerts.setStatus(id, AlertStatus.failed);
      state = state.copyWith(phase: SosPhase.failed, error: '$e');
      unawaited(_haptics.failed());
    }
    if (id != null) _startSharing(id, run);
  }

  /// Location is shared only while the alert is active.
  void _startSharing(String id, int run) {
    if (_sharing != null || !(state.access?.isGranted ?? false)) return;
    _sharing = Timer.periodic(locationEvery, (_) async {
      final fix = await _location.currentFix();
      if (fix == null || run != _run) return;
      await _alerts.updateLocation(id, fix);
      if (run == _run) state = state.copyWith(fix: fix);
    });
  }

  /// "I'm Safe": end the alert and stop sharing the location.
  Future<void> resolve() async {
    final id = state.alertId;
    _run++;
    _stopTimers();
    state = const SosSession();
    if (id != null) await _alerts.resolve(id);
  }
}
