import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinsign_ai/app.dart';
import 'package:kinsign_ai/core/router/app_router.dart';
import 'package:kinsign_ai/core/storage/preferences.dart';
import 'package:kinsign_ai/features/auth/domain/app_user.dart';
import 'package:kinsign_ai/features/auth/domain/user_role.dart';
import 'package:kinsign_ai/features/auth/presentation/providers/session_provider.dart';
import 'package:kinsign_ai/features/contacts/data/mock_contacts_repository.dart';
import 'package:kinsign_ai/features/sos/presentation/providers/sos_providers.dart';
import 'package:kinsign_ai/features/sos/presentation/widgets/sos_widgets.dart';
import 'package:kinsign_ai/features/translate/data/mock_sign_recognizer.dart';
import 'package:kinsign_ai/features/translate/presentation/providers/translate_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'flow2_test.dart' show tap, unmount;

/// Opens the app the way main() does: with the phone's storage.
Future<ProviderContainer> launch(
  WidgetTester tester,
  SharedPreferences prefs,
) async {
  tester.view.physicalSize = const Size(813, 1759);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      signRecognizerProvider.overrideWithValue(MockSignRecognizer()),
      contactsRepositoryProvider.overrideWithValue(MockContactsRepository()),
      mapTilesProvider.overrideWithValue(false),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const KinSignApp()),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  testWidgets('first launch opens Welcome', (tester) async {
    final c = await launch(tester, prefs);
    expect(find.text('Small signs.\nBig connections.'), findsOneWidget);
    expect(c.read(sessionProvider), isNull);
    await unmount(tester);
  });

  testWidgets('signed in -> app closed -> opens Home, still signed in', (
    tester,
  ) async {
    var c = await launch(tester, prefs);
    c.read(sessionProvider.notifier).signIn('misbah@test.pk');
    c
        .read(sessionProvider.notifier)
        .update(
          c
              .read(sessionProvider)!
              .copyWith(name: 'Misbah Khan', phone: '03001234567'),
        );
    await unmount(tester);

    // Android stopped the app; the user opens it again.
    c = await launch(tester, prefs);
    expect(find.text('HELLO, MISBAH'), findsOneWidget);
    final user = c.read(sessionProvider)!;
    expect(user.name, 'Misbah Khan');
    expect(user.phone, '03001234567');
    expect(user.role, UserRole.deaf);
    await unmount(tester);
  });

  testWidgets('Skip keeps the demo user signed in', (tester) async {
    var c = await launch(tester, prefs);
    c.read(appRouterProvider).go(AppRoutes.signIn);
    await tester.pumpAndSettle();
    await tap(tester, find.text('skip'));
    expect(find.text('HELLO, MISBAH'), findsOneWidget);
    await unmount(tester);

    c = await launch(tester, prefs);
    expect(c.read(sessionProvider)?.id, 'misbah');
    expect(find.text('HELLO, MISBAH'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('a saved guardian opens Guardian Home', (tester) async {
    var c = await launch(tester, prefs);
    c
        .read(sessionProvider.notifier)
        .update(
          const AppUser(id: 'abbu', name: 'Abbu', role: UserRole.guardian),
        );
    await unmount(tester);

    c = await launch(tester, prefs);
    expect(find.text('HELLO, ABBU'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Log Out forgets the user: next launch opens Welcome', (
    tester,
  ) async {
    var c = await launch(tester, prefs);
    c.read(sessionProvider.notifier).signIn('');
    await unmount(tester);

    c = await launch(tester, prefs);
    await tap(tester, find.text('Profile'));
    await tap(tester, find.text('Log Out'));
    await tap(tester, find.widgetWithText(TextButton, 'Log Out'));
    expect(find.text('Welcome Back!'), findsOneWidget);
    await unmount(tester);

    c = await launch(tester, prefs);
    expect(c.read(sessionProvider), isNull);
    expect(find.text('Small signs.\nBig connections.'), findsOneWidget);
    await unmount(tester);
  });
}
