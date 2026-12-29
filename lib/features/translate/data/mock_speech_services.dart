import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/speech_services.dart';

/// Pretends to hear a sentence, one word at a time.
class MockSpeechToText implements SpeechToText {
  MockSpeechToText({
    this.sentences = const [
      'Nice to meet you, how can I help?',
      'Did you eat anything outside yesterday?',
    ],
    this.wordInterval = const Duration(milliseconds: 280),
  });

  final List<String> sentences;
  final Duration wordInterval;

  int _sentence = 0;
  Timer? _timer;
  StreamController<String>? _controller;

  @override
  Stream<String> listen({String locale = 'en-PK'}) {
    _close();
    final words = sentences[_sentence++ % sentences.length].split(' ');
    final controller = StreamController<String>();
    _controller = controller;
    var count = 0;
    _timer = Timer.periodic(wordInterval, (t) {
      if (count >= words.length) {
        t.cancel();
        return;
      }
      count++;
      controller.add(words.take(count).join(' '));
    });
    controller.onCancel = _close;
    return controller.stream;
  }

  @override
  Future<void> stop() async => _close();

  void _close() {
    _timer?.cancel();
    _timer = null;
    final c = _controller;
    _controller = null;
    if (c != null && !c.isClosed) c.close();
  }
}

/// Pretends to speak: waits about as long as speaking would take.
class MockTextToSpeech implements TextToSpeech {
  MockTextToSpeech({this.perWord = const Duration(milliseconds: 300)});

  final Duration perWord;
  Completer<void>? _speaking;
  Timer? _timer;

  /// Everything spoken so far (useful in tests).
  final List<String> spoken = [];

  @override
  Future<void> speak(String text, {String locale = 'en-PK'}) {
    _finish();
    spoken.add(text);
    debugPrint('[MockTextToSpeech] speaking: $text');
    final words = text.trim().isEmpty
        ? 0
        : text.trim().split(RegExp(r'\s+')).length;
    final done = Completer<void>();
    _speaking = done;
    _timer = Timer(perWord * words, _finish);
    return done.future;
  }

  @override
  Future<void> stop() async => _finish();

  void _finish() {
    _timer?.cancel();
    _timer = null;
    final c = _speaking;
    _speaking = null;
    if (c != null && !c.isCompleted) c.complete();
  }
}
