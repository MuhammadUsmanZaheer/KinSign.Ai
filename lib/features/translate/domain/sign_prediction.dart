/// One sign the model recognised from the camera.
class SignPrediction {
  const SignPrediction({
    required this.word,
    required this.confidence,
    this.alternatives = const [],
  });

  /// The recognised word, e.g. "HELLO".
  final String word;

  /// Model confidence from 0 to 1.
  final double confidence;

  /// Other likely words, best first. Shown as "Did you mean?" suggestions.
  final List<String> alternatives;

  /// Below this the app never shows the word: it asks the user to sign again.
  static const double minConfidence = 0.6;

  /// Accepted, but highlighted on the review screen so the user can check it.
  static const double clearConfidence = 0.75;

  bool get isAccepted => confidence >= minConfidence;
  bool get isUnclear => isAccepted && confidence < clearConfidence;
}
