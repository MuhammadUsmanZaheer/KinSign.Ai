import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kinsign_ai/app.dart';

Future<void> pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(813, 1759);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const ProviderScope(child: KinSignApp()));
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('starts on Welcome and walks onboarding to Sign In', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Small signs.\nBig connections.'), findsOneWidget);

    await tapText(tester, "Let's Get Started");
    expect(find.text('Bridge the Silence'), findsOneWidget);

    await tapText(tester, 'Next');
    expect(find.text('Empowering Deaf\n& Mute Users'), findsOneWidget);

    await tapText(tester, 'Next');
    expect(find.text('Trusted Guardian & SOS\nSupport'), findsOneWidget);

    await tapText(tester, 'Next');
    expect(find.text('Welcome Back!'), findsOneWidget);
  });

  testWidgets('Sign In validates empty fields', (tester) async {
    await pumpApp(tester);
    await tapText(tester, "Let's Get Started");
    await tapText(tester, 'Skip');

    await tapText(tester, 'Sign In');
    expect(find.text('Enter your email or phone number'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });

  testWidgets('sign-up flow: Create Account -> Select Role -> Consent -> '
      'SOS Setup -> Guardian Setup -> Dashboard', (tester) async {
    await pumpApp(tester);
    await tapText(tester, "Let's Get Started");
    await tapText(tester, 'Skip');
    await tapText(tester, 'Sign up');
    expect(
      find.text('Start your sign language journey today.'),
      findsOneWidget,
    );

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Misbah Hamid');
    await tester.enterText(fields.at(1), 'misbah@example.com');
    await tester.enterText(fields.at(2), 'password123');
    await tester.enterText(fields.at(3), 'password123');
    await tapText(tester, 'Create Account');
    expect(find.text('Select Your Role(Must Choose one)'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Deaf User'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Next');
    expect(find.text('Before we start'), findsOneWidget);

    // Allow & Continue does nothing until the user agrees.
    await tapText(tester, 'Allow & Continue');
    expect(find.text('Before we start'), findsOneWidget);
    await tester.tap(
      find.bySemanticsLabel('I agree to the Privacy Policy and Terms of Use'),
    );
    await tester.pumpAndSettle();
    await tapText(tester, 'Allow & Continue');
    expect(find.text('Emergency SOS Setup'), findsOneWidget);

    await tapText(tester, 'Save & Continue');
    expect(find.text('Set Your Emergency\nGuardian'), findsOneWidget);

    await tapText(tester, 'Save Guardian & Continue');
    expect(find.text('What would you like to do today?'), findsOneWidget);
  });

  testWidgets('Guardian role goes to Guardian Home', (tester) async {
    await pumpApp(tester);
    await tapText(tester, "Let's Get Started");
    await tapText(tester, 'Skip');
    await tapText(tester, 'Sign up');
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Bilal Arif');
    await tester.enterText(fields.at(1), '03001234567');
    await tester.enterText(fields.at(2), 'password123');
    await tester.enterText(fields.at(3), 'password123');
    await tapText(tester, 'Create Account');

    await tester.tap(find.bySemanticsLabel('Guardian'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Next');
    expect(find.text('Guardian Home (Flow 4)'), findsOneWidget);
  });

  testWidgets('SOS Setup allows at most 3 contacts', (tester) async {
    await pumpApp(tester);
    await tapText(tester, "Let's Get Started");
    await tapText(tester, 'Skip');
    await tapText(tester, 'Sign up');
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Aiman Hassan');
    await tester.enterText(fields.at(1), 'aiman@example.com');
    await tester.enterText(fields.at(2), 'password123');
    await tester.enterText(fields.at(3), 'password123');
    await tapText(tester, 'Create Account');
    await tester.tap(find.bySemanticsLabel('Mute User'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Next');
    await tapText(tester, 'Not now');

    for (var i = 0; i < 4; i++) {
      await tapText(tester, '+ Add Another Contact');
    }
    expect(find.text('Contact Name'), findsNWidgets(3));
  });
}
