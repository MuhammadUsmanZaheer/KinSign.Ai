import 'dart:async';

import '../domain/sign_prediction.dart';
import '../domain/sign_recognizer.dart';

/// Sample predictions so the screens can be built before the real model.
///
/// It plays a script: "HELLO HOW ARE YOU", then an unsure sign (42%, so the
/// app asks to sign again), then "I NEED WATER(61%) PLEASE". Each [start]
/// continues where the last one stopped; after the end it starts over.
class MockSignRecognizer implements SignRecognizer {
  MockSignRecognizer({
    this.interval = const Duration(milliseconds: 1200),
    this.script = translationScript,
  });

  final Duration interval;

  /// The predictions to play, in order.
  final List<SignPrediction> script;

  /// Default script for Live Translation (15).
  static const List<SignPrediction> translationScript = [
    SignPrediction(word: 'HELLO', confidence: 0.96),
    SignPrediction(word: 'HOW', confidence: 0.91),
    SignPrediction(word: 'ARE', confidence: 0.93),
    SignPrediction(word: 'YOU', confidence: 0.95),
    SignPrediction(
      word: 'HELP',
      confidence: 0.42,
      alternatives: ['HELP', 'HELLO'],
    ),
    SignPrediction(word: 'I', confidence: 0.94),
    SignPrediction(word: 'NEED', confidence: 0.9),
    SignPrediction(
      word: 'WATER',
      confidence: 0.61,
      alternatives: ['WATER', 'WAIT', 'WASH'],
    ),
    SignPrediction(word: 'PLEASE', confidence: 0.92),
  ];

  int _next = 0;
  Timer? _timer;
  StreamController<SignPrediction>? _controller;

  @override
  Stream<SignPrediction> start() {
    _stopTimer();
    final controller = StreamController<SignPrediction>();
    _controller = controller;
    _timer = Timer.periodic(interval, (_) {
      if (_next >= script.length) {
        // Script finished: the user has stopped signing. The next start()
        // plays it again from the beginning.
        _next = 0;
        _stopTimer();
        return;
      }
      controller.add(script[_next++]);
    });
    controller.onCancel = _stopTimer;
    return controller.stream;
  }

  @override
  Future<void> stop() async => _stopTimer();

  /// Starts the script again from the first sign.
  void reset() => _next = 0;

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
    final c = _controller;
    _controller = null;
    if (c != null && !c.isClosed) c.close();
  }
}
