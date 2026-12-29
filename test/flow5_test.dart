import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinsign_ai/app.dart';
import 'package:kinsign_ai/core/router/app_router.dart';
import 'package:kinsign_ai/features/auth/presentation/providers/session_provider.dart';
import 'package:kinsign_ai/features/contacts/data/mock_contacts_repository.dart';
import 'package:kinsign_ai/features/learning/presentation/providers/learning_providers.dart';
import 'package:kinsign_ai/features/profile_settings/domain/app_settings.dart';
import 'package:kinsign_ai/features/profile_settings/presentation/providers/profile_providers.dart';
import 'package:kinsign_ai/features/sos/presentation/providers/sos_providers.dart';
import 'package:kinsign_ai/features/translate/data/mock_sign_recognizer.dart';
import 'package:kinsign_ai/features/translate/data/mock_speech_services.dart';
import 'package:kinsign_ai/features/translate/presentation/providers/translate_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'flow2_test.dart' show loadRealFonts, tap, unmount;

/// Two days after the demo's last lesson (14 Nov 2026, 6:15 PM).
final _now = DateTime(2026, 11, 14, 20);

class Harness {
  Harness(this.container, this.tts, this.links, this.pdfs);

  final ProviderContainer container;
  final MockTextToSpeech tts;
  final List<Uri> links;
  final List<String> pdfs;
}

Future<Harness> pump(
  WidgetTester tester,
  String location, {
  SharedPreferences? prefs,
  double width = 406.5,
  double height = 879.5,
}) async {
  tester.view.physicalSize = Size(width * 2, height * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final tts = MockTextToSpeech(perWord: Duration.zero);
  final links = <Uri>[];
  final pdfs = <String>[];
  final container = ProviderContainer(
    overrides: [
      signRecognizerProvider.overrideWithValue(MockSignRecognizer()),
      textToSpeechProvider.overrideWithValue(tts),
      contactsRepositoryProvider.overrideWithValue(MockContactsRepository()),
      sharedPreferencesProvider.overrideWithValue(prefs),
      clockProvider.overrideWithValue(() => _now),
      linkLauncherProvider.overrideWithValue((uri) async {
        links.add(uri);
        return true;
      }),
      pdfSharerProvider.overrideWithValue((Uint8List bytes, String name) async {
        expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
        pdfs.add(name);
      }),
      photoPickerProvider.overrideWithValue((_) async => null),
    ],
  );
  addTearDown(container.dispose);
  // With phone storage nobody is signed in yet: sign in as the demo user.
  container.read(sessionProvider.notifier).signIn('');
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const KinSignApp()),
  );
  container.read(appRouterProvider).go(location);
  await tester.pumpAndSettle();
  return Harness(container, tts, links, pdfs);
}

/// Closes the keyboard first, as a user would, then taps [label].
Future<void> save(WidgetTester tester, String label) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tap(tester, find.text(label));
}

Future<void> back(WidgetTester tester) async {
  await tap(tester, find.byTooltip('Back'));
}

void main() {
  testWidgets('09 shows the user, role and Flow 3 numbers', (tester) async {
    final h = await pump(tester, AppRoutes.profile);
    expect(find.text('Misbah Hamid'), findsOneWidget);
    expect(find.text('Deaf User · Active Learner'), findsOneWidget);

    final c = h.container;
    final progress = c.read(learningProgressProvider);
    final courses = c.read(coursesProvider);
    final started = courses.where((x) => progress.doneCount(x) > 0).length;
    expect(find.bySemanticsLabel('Courses: $started'), findsOneWidget);
    // Finished lessons on 12 and 14 Nov; today is 14 Nov.
    expect(find.bySemanticsLabel('Streak: 1 Day'), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        'Badges: ${progress.badges.length}/${c.read(badgesProvider).length}',
      ),
      findsOneWidget,
    );
    await unmount(tester);
  });

  testWidgets('09 menu opens 11, 10, 17, 12 and Help & Support', (
    tester,
  ) async {
    await pump(tester, AppRoutes.profile);

    await tap(tester, find.text('Edit Profile Details'));
    expect(find.text('Personal information'), findsOneWidget);
    await back(tester);

    await tap(tester, find.text('Learning Progress & History'));
    expect(find.text('Recent Learning History'), findsOneWidget);
    await back(tester);

    await tap(tester, find.text('Manage Emergency Contacts'));
    await tester.scrollUntilVisible(
      find.textContaining('Abbu'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Abbu - 0300'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tap(tester, find.text('App Settings'));
    expect(find.text('Make KinSign feel like you.'), findsOneWidget);
    await back(tester);

    await tap(tester, find.byTooltip('App Settings'));
    expect(find.text('Make KinSign feel like you.'), findsOneWidget);
    await back(tester);

    await tap(tester, find.text('Help & Support'));
    await tester.pumpAndSettle();
    // The Help & Support section is on screen.
    expect(
      tester.getBottomLeft(find.textContaining('Email:')).dy,
      lessThan(879),
    );
    expect(find.textContaining('Support Helpline'), findsOneWidget);
    await back(tester);
    expect(find.text('Misbah Hamid'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('11: name is required; saving updates 09', (tester) async {
    await pump(tester, AppRoutes.profile);
    await tap(tester, find.text('Edit Profile Details'));

    final name = find.widgetWithText(TextFormField, 'Misbah Hamid');
    await tester.enterText(name, '');
    await save(tester, 'Save Changes');
    expect(find.text('Enter your full name'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Misbah Khan');
    await tester.enterText(find.byType(TextFormField).at(1), 'not-an-email');
    await save(tester, 'Save Changes');
    expect(find.text('Enter a valid email address'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), 'misbah@test.pk');
    await tester.enterText(find.byType(TextFormField).at(2), '12');
    await save(tester, 'Save Changes');
    expect(find.text('Enter a valid phone number'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(2), '');
    await save(tester, 'Save Changes');
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Misbah Khan'), findsOneWidget); // back on 09
    await unmount(tester);
  });

  testWidgets('11: a contact added here shows on 17 (max 3)', (tester) async {
    final h = await pump(tester, AppRoutes.editProfile);
    expect(find.text('Abbu'), findsOneWidget);

    await tap(tester, find.text('Add New Contact'));
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Bhai');
    await tester.enterText(find.widgetWithText(TextFormField, 'Phone'), '0300');
    await tap(tester, find.text('Done'));
    // Same validation as 17.
    expect(find.text('Use 03XXXXXXXXX or +923XXXXXXXXX'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone'),
      '0300 1234567',
    );
    await tap(tester, find.text('Done'));
    expect(find.text('Bhai'), findsOneWidget);
    expect(find.text('03001234567'), findsOneWidget);
    // Three contacts: no more "Add".
    expect(find.text('Add New Contact'), findsNothing);
    expect(find.text('You can add up to 3 contacts.'), findsOneWidget);

    // Not saved until "Save Changes".
    expect(h.container.read(contactsProvider).length, 2);
    await save(tester, 'Save Changes');
    expect(h.container.read(contactsProvider).map((g) => g.name), [
      'Abbu',
      'Ammi',
      'Bhai',
    ]);

    h.container.read(appRouterProvider).push(AppRoutes.sosSettings);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.textContaining('Bhai'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Bhai - 03001234567'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Help & Support scrolls 11 on a small phone', (tester) async {
    await pump(tester, AppRoutes.helpSupport, width: 360, height: 640);
    final list = tester.state<ScrollableState>(find.byType(Scrollable).first);
    expect(list.position.pixels, greaterThan(0));
    expect(
      tester.getBottomLeft(find.textContaining('Email:')).dy,
      lessThan(640),
    );
    await unmount(tester);
  });

  testWidgets('11: Help & Support opens the dialer and the email app', (
    tester,
  ) async {
    final h = await pump(tester, AppRoutes.helpSupport);
    await tap(tester, find.textContaining('Support Helpline'));
    await tap(tester, find.textContaining('Email:'));
    expect(h.links.map((u) => u.scheme), ['tel', 'mailto']);
    await unmount(tester);
  });

  testWidgets('10 lists lessons and exports a PDF', (tester) async {
    final h = await pump(tester, AppRoutes.learningHistory);
    expect(find.text('PSL Alphabet · Lesson 2'), findsOneWidget);
    expect(find.text('14 Nov 2026 · 6:15 PM'), findsOneWidget);
    expect(find.text('Score: 95%'), findsOneWidget);
    expect(find.text('Score: 88%'), findsOneWidget);
    expect(find.bySemanticsLabel('Average Accuracy: 92%'), findsOneWidget);
    expect(find.textContaining('ASL'), findsNothing);

    await tap(tester, find.text('Export Progress Report'));
    expect(h.pdfs, ['kinsign-progress-report.pdf']);
    await unmount(tester);
  });

  testWidgets('12: settings apply app-wide and survive a restart', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    var h = await pump(tester, AppRoutes.appSettings, prefs: prefs);
    expect(find.text('PSL'), findsOneWidget);

    await tap(tester, find.bySemanticsLabel(RegExp('^App language: .*Urdu')));
    // 150% text.
    final slider = find.byType(Slider);
    await tester.ensureVisible(slider);
    await tester.pumpAndSettle();
    await tester.drag(slider, const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(find.text('150%'), findsOneWidget);

    await tap(tester, find.text('High contrast'));
    await tap(tester, find.bySemanticsLabel('Dark mode: On'));
    await tap(tester, find.text('Review text before speaking'));
    // Nothing changes before Save.
    expect(h.container.read(appSettingsProvider).textScale, 1.0);

    await tap(tester, find.text('Save App Settings'));
    expect(find.text('Saved'), findsOneWidget);
    var s = h.container.read(appSettingsProvider);
    expect(s.textScale, AppSettings.maxScale);
    expect(s.highContrast, isTrue);
    expect(s.darkMode, DarkMode.on);
    expect(s.reviewBeforeSpeaking, isFalse);

    // App-wide: another screen gets the 1.5x text scaler and the filter.
    h.container.read(appRouterProvider).go(AppRoutes.dashboard);
    await tester.pumpAndSettle();
    final ctx = tester.element(find.text('HELLO, MISBAH'));
    expect(MediaQuery.textScalerOf(ctx).scale(10), closeTo(15, 0.01));
    expect(find.byType(ColorFiltered), findsWidgets);
    await unmount(tester);

    // "Restart": a new app with the same phone storage.
    h = await pump(tester, AppRoutes.profile, prefs: prefs);
    s = h.container.read(appSettingsProvider);
    expect(s.textScale, AppSettings.maxScale);
    expect(s.language, AppLanguage.urdu);
    expect(s.darkMode, DarkMode.on);
    await unmount(tester);
  });

  testWidgets('review off: Translate to Speech speaks without 31', (
    tester,
  ) async {
    final h = await pump(tester, AppRoutes.translate);
    await h.container
        .read(appSettingsProvider.notifier)
        .save(const AppSettings(reviewBeforeSpeaking: false));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 1200));
    }
    await tap(tester, find.text('Translate to Speech'));
    expect(find.text('Check your message'), findsNothing);
    expect(h.tts.spoken, ['Hello how are you?']);
    await unmount(tester);
  });

  testWidgets('Log Out -> confirm -> Sign In, Back does not return', (
    tester,
  ) async {
    final h = await pump(tester, AppRoutes.profile);
    await tap(tester, find.text('Log Out'));
    await tap(tester, find.text('Cancel'));
    expect(find.text('Misbah Hamid'), findsOneWidget);

    await tap(tester, find.text('Log Out'));
    await tap(tester, find.widgetWithText(TextButton, 'Log Out'));
    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(h.container.read(sessionProvider), isNull);
    expect(h.container.read(appRouterProvider).canPop(), isFalse);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Misbah Hamid'), findsNothing);
    await unmount(tester);
  });

  group('no overflow at 360 px and 150% text (real fonts)', () {
    setUpAll(loadRealFonts);
    for (final route in [
      AppRoutes.profile,
      AppRoutes.editProfile,
      AppRoutes.learningHistory,
      AppRoutes.appSettings,
    ]) {
      for (final scale in [1.0, 1.5]) {
        testWidgets('$route @ ${scale}x', (tester) async {
          SharedPreferences.setMockInitialValues({'settings.textScale': scale});
          final prefs = await SharedPreferences.getInstance();
          await pump(tester, route, prefs: prefs, width: 360, height: 740);
          expect(tester.takeException(), isNull);
          // Scroll to the bottom too.
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -3000),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await unmount(tester);
        });
      }
    }
  });
}
