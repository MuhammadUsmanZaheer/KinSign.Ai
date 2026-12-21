import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinsign_ai/app.dart';
import 'package:kinsign_ai/core/router/app_router.dart';
import 'package:kinsign_ai/core/utils/validators.dart';
import 'package:kinsign_ai/features/contacts/data/mock_contacts_repository.dart';
import 'package:kinsign_ai/features/contacts/domain/guardian.dart';
import 'package:kinsign_ai/features/sos/data/mock_alert_repository.dart';
import 'package:kinsign_ai/features/sos/data/mock_sos_services.dart';
import 'package:kinsign_ai/features/sos/domain/sos_alert.dart';
import 'package:kinsign_ai/features/sos/domain/sos_services.dart';
import 'package:kinsign_ai/features/sos/presentation/providers/sos_providers.dart';
import 'package:kinsign_ai/features/sos/presentation/widgets/sos_widgets.dart';
import 'package:kinsign_ai/features/translate/domain/sign_prediction.dart';
import 'package:kinsign_ai/features/translate/domain/sign_recognizer.dart';
import 'package:kinsign_ai/features/translate/presentation/providers/translate_providers.dart';

import 'flow2_test.dart' show loadRealFonts;

/// The sign model failed to load. SOS must not care.
class _BrokenRecognizer implements SignRecognizer {
  @override
  Stream<SignPrediction> start() => Stream.error(StateError('model missing'));
  @override
  Future<void> stop() async {}
}

class SosHarness {
  SosHarness(
    this.container,
    this.location,
    this.dialer,
    this.haptics,
    this.sms,
  );

  final ProviderContainer container;
  final MockLocationService location;
  final RecordingDialer dialer;
  final RecordingHaptics haptics;
  final MockSmsService sms;

  MockAlertRepository get alerts =>
      container.read(alertRepositoryProvider) as MockAlertRepository;
  MockNotificationService get server =>
      container.read(notificationServiceProvider) as MockNotificationService;
  SosSession get session => container.read(sosControllerProvider);
  PinStore get pins => container.read(pinStoreProvider);

  List<SosAlert> userAlerts() => [
    for (final id in ['alert-1', 'alert-2']) ?alerts.byId(id),
  ];
}

/// Starts the app at [location] with every SOS service mocked: no network,
/// no GPS, no dialer, no vibration.
Future<SosHarness> pumpSos(
  WidgetTester tester,
  String location, {
  LocationAccess access = LocationAccess.granted,
  List<Guardian>? contacts,
  String? pin,
  double width = 406.5,
  double height = 879.5,
}) async {
  tester.view.physicalSize = Size(width * 2, height * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final loc = MockLocationService(state: access);
  final dialer = RecordingDialer();
  final haptics = RecordingHaptics();
  final sms = MockSmsService();
  final container = ProviderContainer(
    overrides: [
      signRecognizerProvider.overrideWithValue(_BrokenRecognizer()),
      locationServiceProvider.overrideWithValue(loc),
      dialerProvider.overrideWithValue(dialer),
      sosHapticsProvider.overrideWithValue(haptics),
      smsServiceProvider.overrideWithValue(sms),
      pinStoreProvider.overrideWithValue(MemoryPinStore(pin)),
      mapTilesProvider.overrideWithValue(false),
      contactsRepositoryProvider.overrideWithValue(
        MockContactsRepository(contacts),
      ),
    ],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const KinSignApp()),
  );
  container.read(appRouterProvider).go(location);
  await tester.pumpAndSettle();
  return SosHarness(container, loc, dialer, haptics, sms);
}

/// Removes the app and stops every timer (countdown, location, mock server).
Future<void> finish(WidgetTester tester, SosHarness sos) async {
  await tester.pumpWidget(const SizedBox());
  sos.container.dispose();
  await tester.pump(const Duration(seconds: 1));
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder get sosButton => find.bySemanticsLabel('Send SOS alert');

Future<void> swipeUp(WidgetTester tester) async {
  await tester.ensureVisible(sosButton);
  await tester.drag(sosButton, const Offset(0, -140));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// Countdown, sending, and "Sent" until 27 opens.
Future<void> waitUntilLive(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
  await tester.pump(const Duration(milliseconds: 700)); // server answers
  await tester.pump(const Duration(milliseconds: 1300)); // "Sent" shown
  await tester.pumpAndSettle();
}

void main() {
  group('rules', () {
    test('contact phone: 03XXXXXXXXX or +923XXXXXXXXX only', () {
      expect(Validators.contactPhone('03001234567'), isNull);
      expect(Validators.contactPhone('+923001234567'), isNull);
      expect(Validators.contactPhone('0300-123 4567'), isNull);
      expect(Validators.contactPhone('00923001234567'), isNotNull);
      expect(Validators.contactPhone('0300123456'), isNotNull);
      expect(Validators.contactPhone('04201234567'), isNotNull);
    });

    test('Guardian PIN is exactly 4 digits', () {
      expect(Validators.pin('1234'), isNull);
      expect(Validators.pin('123'), isNotNull);
      expect(Validators.pin('12345'), isNotNull);
      expect(Validators.pin('12a4'), isNotNull);
    });

    test('SOS code never imports the AI, camera or SMS sending', () {
      for (final file in Directory(
        'lib/features/sos',
      ).listSync(recursive: true)) {
        if (file is! File || !file.path.endsWith('.dart')) continue;
        final imports = file
            .readAsLinesSync()
            .where((l) => l.startsWith('import '))
            .join('\n');
        expect(
          imports,
          isNot(contains('features/translate')),
          reason: file.path,
        );
        expect(imports, isNot(contains('camera')), reason: file.path);
        expect(imports, isNot(contains('telephony')), reason: file.path);
      }
    });

    test('the manifest asks only for the SOS permissions', () {
      final manifest = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync();
      final permissions = RegExp(
        r'uses-permission android:name="android\.permission\.(\w+)"',
      ).allMatches(manifest).map((m) => m[1]).toSet();
      expect(permissions, {
        'ACCESS_FINE_LOCATION',
        'ACCESS_COARSE_LOCATION',
        'POST_NOTIFICATIONS',
        'VIBRATE',
        'INTERNET',
      });
    });
  });

  testWidgets('dashboard SOS -> 21; swipe -> countdown -> cancel', (
    tester,
  ) async {
    final sos = await pumpSos(tester, AppRoutes.dashboard);
    await tap(tester, find.bySemanticsLabel(RegExp(r'^Emergency SOS$')));
    expect(find.text('Activate SOS Alert'), findsOneWidget);
    expect(
      find.text('14 Nov 2026 10:15 AM - Alerts Sent to 3 Contacts'),
      findsOneWidget,
    );

    await swipeUp(tester);
    expect(find.text('Sending SOS…'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('Push alert to 2 guardians'), findsOneWidget);
    expect(find.text('Waiting'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('4'), findsOneWidget);
    expect(find.text('Location captured'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    expect(sos.haptics.events, ['tick', 'tick']);

    await tap(tester, find.text('Cancel SOS'));
    expect(find.text('Activate SOS Alert'), findsOneWidget);
    expect(find.text('SOS cancelled. No one was alerted.'), findsOneWidget);
    expect(sos.haptics.events.last, 'cancelled');
    expect(sos.userAlerts(), isEmpty);
    expect(sos.session.phase, SosPhase.idle);

    // Nothing is sent later either.
    await tester.pump(const Duration(seconds: 10));
    expect(sos.userAlerts(), isEmpty);
    await finish(tester, sos);
  });

  testWidgets('press and hold also sends; system back cancels', (tester) async {
    final sos = await pumpSos(tester, AppRoutes.sos);
    final gesture = await tester.startGesture(tester.getCenter(sosButton));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.text('Sending SOS…'), findsNothing); // not yet: 2 s hold
    await tester.pump(const Duration(milliseconds: 1100));
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Sending SOS…'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('SOS cancelled. No one was alerted.'), findsOneWidget);
    expect(sos.userAlerts(), isEmpty);
    await finish(tester, sos);
  });

  testWidgets('swipe -> sent -> live location -> I\'m Safe', (tester) async {
    final sos = await pumpSos(tester, AppRoutes.sos);
    await swipeUp(tester);
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text('Sending'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('SOS sent'), findsOneWidget);
    expect(find.text('Sent'), findsWidgets);
    expect(sos.haptics.events.last, 'sent');
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    // 27: the alert record and what the guardians got.
    expect(find.text('Your guardians can see you'), findsOneWidget);
    expect(find.text('Near Mall Road, Lahore'), findsOneWidget);
    final alert = sos.userAlerts().single;
    expect(alert.status, AlertStatus.sent);
    expect(alert.userId, MockAlertRepository.demoUserId);
    expect(alert.location, isNotNull);
    expect(alert.toFirestore().keys, [
      'userId',
      'time',
      'lat',
      'lng',
      'status',
      'acknowledgedBy',
    ]);
    await tester.pump(const Duration(seconds: 6));
    expect(find.bySemanticsLabel('Abbu: Seen'), findsOneWidget);
    expect(find.bySemanticsLabel('Ammi: Sending…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(find.bySemanticsLabel('Ammi: Delivered by SMS'), findsOneWidget);
    expect(sos.sms.sent, ['Ammi']);

    // Location is shared every 15 s while the SOS is on.
    final before = sos.location.fixes;
    await tester.pump(const Duration(seconds: 15));
    expect(sos.location.fixes, before + 1);

    await tap(tester, find.text('Call Rescue 1122'));
    expect(sos.dialer.dialled, ['1122']);

    await tap(tester, find.text('I’m Safe · Stop Sharing'));
    await tap(tester, find.text('I’m safe'));
    expect(find.text('HELLO, MISBAH'), findsOneWidget);
    expect(
      find.text('SOS ended. Your location is no longer shared.'),
      findsOneWidget,
    );
    expect(sos.userAlerts().single.status, AlertStatus.resolved);

    // Sharing stopped.
    final after = sos.location.fixes;
    await tester.pump(const Duration(seconds: 31));
    expect(sos.location.fixes, after);
    await finish(tester, sos);
  });

  testWidgets('the Guardian PIN is needed to stop an active SOS', (
    tester,
  ) async {
    final sos = await pumpSos(tester, AppRoutes.sos, pin: '1234');
    await swipeUp(tester);
    await waitUntilLive(tester);

    await tap(tester, find.text('I’m Safe · Stop Sharing'));
    await tester.enterText(find.byType(TextField), '0000');
    await tap(tester, find.text('Confirm'));
    expect(find.text('Wrong PIN. The SOS is still on.'), findsOneWidget);
    expect(sos.userAlerts().single.isActive, isTrue);

    await tap(tester, find.text('I’m Safe · Stop Sharing'));
    await tester.enterText(find.byType(TextField), '1234');
    await tap(tester, find.text('Confirm'));
    expect(sos.userAlerts().single.status, AlertStatus.resolved);
    await finish(tester, sos);
  });

  testWidgets('location denied: explained, and the alert goes without it', (
    tester,
  ) async {
    final sos = await pumpSos(
      tester,
      AppRoutes.sos,
      access: LocationAccess.denied,
    );
    expect(
      find.text(
        'Location permission is off. Your SOS will be sent without your '
        'location.',
      ),
      findsOneWidget,
    );

    await swipeUp(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('No location'), findsOneWidget);
    expect(
      find.text('Location permission is off: sending without it'),
      findsOneWidget,
    );
    await waitUntilLive(tester);
    expect(find.text('Location unavailable'), findsOneWidget);
    expect(
      find.text('Your guardians were alerted without your location.'),
      findsOneWidget,
    );
    final alert = sos.userAlerts().single;
    expect(alert.status, AlertStatus.sent);
    expect(alert.location, isNull);
    expect(sos.location.requests, 0); // never asked mid-emergency

    // Asking: explanation first, then the system dialog.
    await tap(tester, find.text('Turn on location'));
    expect(find.text('Share your location in an emergency?'), findsOneWidget);
    await tap(tester, find.text('Continue'));
    expect(sos.location.requests, 1);
    await finish(tester, sos);
  });

  testWidgets('no contacts saved: warned, SOS still works', (tester) async {
    final sos = await pumpSos(tester, AppRoutes.sos, contacts: const []);
    expect(find.textContaining('No emergency contacts saved'), findsOneWidget);

    await swipeUp(tester);
    expect(find.text('No contacts saved to alert'), findsOneWidget);
    expect(find.text('Skipped'), findsNWidgets(2));
    await waitUntilLive(tester);
    expect(find.textContaining('No guardians were notified'), findsOneWidget);
    expect(sos.userAlerts().single.deliveries, isEmpty);
    expect(sos.sms.sent, isEmpty);
    await tap(tester, find.text('I’m Safe · Stop Sharing'));
    await tap(tester, find.text('I’m safe'));

    await tester.pump(const Duration(seconds: 5));
    await tap(tester, find.bySemanticsLabel(RegExp(r'^Emergency SOS$')));
    await tap(tester, find.text('Add'));
    expect(find.text('Emergency SOS Settings'), findsOneWidget);
    await finish(tester, sos);
  });

  testWidgets('server down: "not sent" in words, vibration, Try again', (
    tester,
  ) async {
    final sos = await pumpSos(tester, AppRoutes.sos);
    sos.server.failNext = true;
    await swipeUp(tester);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text('SOS not sent'), findsOneWidget);
    expect(find.text('Failed'), findsOneWidget);
    expect(sos.haptics.events.last, 'failed');
    expect(sos.userAlerts().single.status, AlertStatus.failed);
    expect(find.text('Call Rescue 1122'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('SOS sent'), findsOneWidget);
    expect(sos.userAlerts().single.status, AlertStatus.sent);
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();
    expect(find.text('Your guardians can see you'), findsOneWidget);
    await finish(tester, sos);
  });

  testWidgets('17: switches, PIN, contacts (max 3, phone format), save', (
    tester,
  ) async {
    final sos = await pumpSos(tester, AppRoutes.sos);
    expect(find.text('Call 1122  Rescue 1122'), findsOneWidget);
    await tap(tester, find.text('MANAGE EMERGENCY CONTACTS'));
    expect(find.text('Emergency SOS Settings'), findsOneWidget);
    expect(find.text('Emergency contacts (2 of 3)'), findsOneWidget);

    await tap(tester, find.text('Show emergency numbers on the SOS screen'));

    await tester.enterText(find.byType(TextField).first, '12');
    await tap(tester, find.text('Save SOS Settings & Continue'));
    expect(find.text('The PIN must be 4 digits'), findsWidgets);
    await tester.enterText(find.byType(TextField).first, '1234');

    await tap(tester, find.text('Add contact'));
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Bhai');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone'),
      '12345',
    );
    await tap(tester, find.text('Done'));
    expect(find.text('Use 03XXXXXXXXX or +923XXXXXXXXX'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone'),
      '+923001112233',
    );
    await tap(tester, find.text('Done'));
    expect(find.text('Emergency contacts (3 of 3)'), findsOneWidget);
    expect(find.text('Bhai - +923001112233'), findsOneWidget);
    expect(find.text('Add contact'), findsNothing);

    await tap(tester, find.text('Save SOS Settings & Continue'));
    expect(find.text('Activate SOS Alert'), findsOneWidget);
    expect(find.text('Call 1122  Rescue 1122'), findsNothing);
    expect(await sos.pins.verify('1234'), isTrue);
    expect(sos.container.read(contactsProvider), hasLength(3));
    await finish(tester, sos);
  });

  testWidgets('28 guardian: SOS card, on my way, view location', (
    tester,
  ) async {
    final sos = await pumpSos(tester, AppRoutes.guardianHome);
    expect(find.text('HELLO, ABBU'), findsOneWidget);
    expect(find.text('You are guardian for Misbah Hamid'), findsOneWidget);
    expect(find.text('Misbah sent an SOS'), findsOneWidget);
    expect(find.text('2 min ago · Near Mall Road, Lahore'), findsOneWidget);
    expect(find.text('14 Nov 2026 · 10:15 AM'), findsOneWidget);
    expect(find.text('10 Nov 2026 · 08:30 PM'), findsOneWidget);

    await tap(tester, find.text('I’m on my way'));
    expect(find.text('On my way ✓'), findsOneWidget);
    final alert = sos.alerts.byId(MockAlertRepository.demoActiveId)!;
    expect(alert.acknowledgedBy, ['Abbu']);

    await tap(tester, find.text('View Location'));
    expect(find.text('Misbah needs help'), findsOneWidget);
    expect(find.text('You’re on your way ✓'), findsOneWidget);
    expect(find.bySemanticsLabel('Abbu: Seen · on the way'), findsOneWidget);
    expect(find.text('I’m Safe · Stop Sharing'), findsNothing);
    await finish(tester, sos);
  });

  group('no overflow on a 360 px wide phone (real fonts)', () {
    setUpAll(loadRealFonts);
    for (final route in [
      AppRoutes.sos,
      AppRoutes.sosSending,
      AppRoutes.sosSettings,
      AppRoutes.guardianHome,
      AppRoutes.guardianAlertPath(MockAlertRepository.demoActiveId),
    ]) {
      testWidgets(route, (tester) async {
        final sos = await pumpSos(
          tester,
          route,
          width: 360,
          height: 740,
          access: LocationAccess.denied,
          contacts: const [],
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull);
        await finish(tester, sos);
      });
    }

    testWidgets('21 -> 26 -> 27 with map and guardians', (tester) async {
      final sos = await pumpSos(tester, AppRoutes.sos, width: 360, height: 740);
      await swipeUp(tester);
      expect(tester.takeException(), isNull);
      await waitUntilLive(tester);
      await tester.pump(const Duration(seconds: 11));
      expect(find.text('Your guardians can see you'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await finish(tester, sos);
    });
  });
}
