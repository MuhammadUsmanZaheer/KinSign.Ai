import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/mock_sign_recognizer.dart';
import '../../data/mock_speech_services.dart';
import '../../data/starter_sign_vocabulary.dart';
import '../../domain/sign_recognizer.dart';
import '../../domain/sign_sequence.dart';
import '../../domain/speech_services.dart';

// The app uses mocks until the real AI is ready. To switch, change these
// providers (or override them in a ProviderScope); screens stay the same.

/// TODO(ai): replace with the camera + MediaPipe + TFLite recogniser.
final signRecognizerProvider = Provider<SignRecognizer>((ref) {
  final recognizer = MockSignRecognizer();
  ref.onDispose(recognizer.stop);
  return recognizer;
});

/// TODO(ai): replace with on-device speech recognition (Urdu and English).
final speechToTextProvider = Provider<SpeechToText>((ref) {
  final stt = MockSpeechToText();
  ref.onDispose(stt.stop);
  return stt;
});

/// TODO(ai): replace with flutter_tts (or similar) for real speech.
final textToSpeechProvider = Provider<TextToSpeech>((ref) {
  final tts = MockTextToSpeech();
  ref.onDispose(tts.stop);
  return tts;
});

final signVocabularyProvider = Provider<SignVocabulary>(
  (ref) => const StarterSignVocabulary(),
);

/// Name shown on the dashboard greeting.
/// TODO(auth): read the signed-in user's name from their profile.
final userFirstNameProvider = Provider<String>((ref) => 'Misbah');
