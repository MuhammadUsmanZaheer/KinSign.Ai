import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kinsign_ai/app.dart';
import 'package:kinsign_ai/core/router/app_router.dart';
import 'package:kinsign_ai/features/translate/data/mock_sign_recognizer.dart';
import 'package:kinsign_ai/features/translate/data/mock_speech_services.dart';
import 'package:kinsign_ai/features/translate/data/starter_sign_vocabulary.dart';
import 'package:kinsign_ai/features/translate/domain/recognised_message.dart';
import 'package:kinsign_ai/features/translate/domain/sign_sequence.dart';
import 'package:kinsign_ai/features/translate/presentation/providers/translate_providers.dart';

const _sign = Duration(milliseconds: 1200);

/// Starts the app at [location] with the mocks, on a phone [width] wide.
Future<(ProviderContainer, MockTextToSpeech)> pumpAt(
  WidgetTester tester,
  String location, {
  double width = 406.5,
  double height = 879.5,
}) async {
  tester.view.physicalSize = Size(width * 2, height * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final tts = MockTextToSpeech(perWord: Duration.zero);
  final container = ProviderContainer(
    overrides: [
      signRecognizerProvider.overrideWithValue(MockSignRecognizer()),
      speechToTextProvider.overrideWithValue(
        MockSpeechToText(wordInterval: const Duration(milliseconds: 50)),
      ),
      textToSpeechProvider.overrideWithValue(tts),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const KinSignApp()),
  );
  container.read(appRouterProvider).go(location);
  await tester.pumpAndSettle();
  return (container, tts);
}

/// Removes the app so timers and streams are cancelled before the test ends.
Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 2));
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Loads the real fonts so text has its real width (the default test font
/// is much wider and would hide or invent overflows).
Future<void> loadRealFonts() async {
  final fonts = <String, List<String>>{};
  for (final f in Directory('assets/fonts').listSync().whereType<File>()) {
    final name = f.uri.pathSegments.last;
    if (!name.endsWith('.ttf')) continue;
    fonts.putIfAbsent(name.split('-').first, () => []).add(f.path);
  }
  for (final MapEntry(key: family, value: files) in fonts.entries) {
    final loader = FontLoader(family);
    for (final path in files) {
      loader.addFont(
        Future.value(ByteData.sublistView(File(path).readAsBytesSync())),
      );
    }
    await loader.load();
  }
}

void main() {
  group('domain', () {
    test('known words get their sign, unknown words are fingerspelled', () {
      final steps = toSignSteps('Hello, Ali!', const StarterSignVocabulary());
      expect(steps.first, isA<WordSign>());
      expect(steps.skip(1).map((s) => (s as LetterSign).letter).join(), 'ALI');
    });

    test('message sentence fixes case', () {
      final m = RecognisedMessage([
        for (final w in ['I', 'NEED', 'WATER']) RecognisedWord(text: w),
      ]);
      expect(m.sentence, 'I need water');
    });
  });

  testWidgets('dashboard cards open the right screens', (tester) async {
    await pumpAt(tester, AppRoutes.dashboard);
    expect(find.text('HELLO, MISBAH'), findsOneWidget);

    await tap(tester, find.text('Learning Sign Language'));
    expect(find.text('E-Learning Modules'), findsOneWidget);

    await tap(tester, find.text('Home'));
    await tap(tester, find.bySemanticsLabel(RegExp('^Emergency SOS\$')));
    expect(find.text('Activate SOS Alert'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tap(tester, find.text('Live Sign Translation'));
    expect(find.text('Live Camera Feed'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('15 -> 29 when unsure -> Try Again -> 15 -> 31 -> Speak', (
    tester,
  ) async {
    final (_, tts) = await pumpAt(tester, AppRoutes.translate);
    expect(find.text('Camera on'), findsOneWidget);

    for (var i = 0; i < 4; i++) {
      await tester.pump(_sign);
    }
    expect(find.text('Hello how are you?'), findsOneWidget);

    // 5th sign is only 42% sure: never show it, ask to sign again (29).
    await tester.pump(_sign);
    expect(find.text('Please sign again'), findsOneWidget);
    expect(find.text('42% · not sure'), findsOneWidget);
    expect(find.text('HELP'), findsOneWidget);

    await tap(tester, find.text('Try Again'));
    expect(find.text('Please sign again'), findsNothing);
    for (var i = 0; i < 4; i++) {
      await tester.pump(_sign);
    }
    expect(find.text('Hello how are you I need water please?'), findsOneWidget);

    await tap(tester, find.text('Translate to Speech'));
    expect(find.text('Check your message'), findsOneWidget);
    // WATER was 61%: accepted but highlighted.
    expect(find.text('WATER · 61%'), findsOneWidget);

    await tap(tester, find.text('Thank you'));
    expect(find.widgetWithText(TextField, 'Thank you'), findsOneWidget);

    await tap(tester, find.text('Speak'));
    expect(tts.spoken, ['Thank you']);
    await unmount(tester);
  });

  testWidgets('31: fix an unclear word from the suggestions', (tester) async {
    final (container, _) = await pumpAt(tester, AppRoutes.dashboard);
    container
        .read(appRouterProvider)
        .push(
          AppRoutes.reviewSpeak,
          extra: const RecognisedMessage([
            RecognisedWord(text: 'I'),
            RecognisedWord(text: 'NEED'),
            RecognisedWord(
              text: 'WATER',
              confidence: 0.61,
              alternatives: ['WATER', 'WAIT'],
            ),
          ]),
        );
    await tester.pumpAndSettle();
    await tap(tester, find.text('WATER · 61%'));
    await tap(tester, find.text('WAIT'));
    expect(find.widgetWithText(TextField, 'I need wait'), findsOneWidget);
    expect(find.text('WAIT'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('22 fingerspells unknown words and opens 30', (tester) async {
    await pumpAt(tester, AppRoutes.textToSign);
    await tester.enterText(find.byType(TextField), 'Hello Ali');
    await tap(tester, find.text('Convert to Sign Language'));
    // "hello" has a sign; "Ali" is not in the vocabulary, so it is spelled.
    expect(find.text('Stop'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1700));
    expect(find.text('FINGERSPELLING'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Fingerspelling ALI')), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Convert to Sign Language'), findsOneWidget);

    await tap(tester, find.text('Face-to-face'));
    expect(find.text('Face-to-Face'), findsOneWidget);
    expect(find.text('FOR THE HEARING PERSON'), findsOneWidget);

    // "Show caption in sign" goes back to 22 and signs the caption.
    await tap(tester, find.text('Show caption in sign'));
    expect(
      find.widgetWithText(TextField, 'Did you eat anything outside yesterday?'),
      findsOneWidget,
    );
    await unmount(tester);
  });

  group('no overflow on a 360 px wide phone (real fonts)', () {
    setUpAll(loadRealFonts);
    for (final route in [
      AppRoutes.dashboard,
      AppRoutes.translate,
      AppRoutes.reviewSpeak,
      AppRoutes.textToSign,
      AppRoutes.faceToFace,
      AppRoutes.learn,
      AppRoutes.sos,
    ]) {
      testWidgets(route, (tester) async {
        await pumpAt(tester, route, width: 360, height: 740);
        expect(tester.takeException(), isNull);
        if (route == AppRoutes.translate) {
          // Also check the Sign Again state.
          for (var i = 0; i < 5; i++) {
            await tester.pump(_sign);
          }
          expect(find.text('Please sign again'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
        await unmount(tester);
      });
    }
  });
}
