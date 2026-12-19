import 'sign_prediction.dart';

/// A word in a message built from signs, with how sure the model was.
class RecognisedWord {
  const RecognisedWord({
    required this.text,
    this.confidence = 1,
    this.alternatives = const [],
  });

  factory RecognisedWord.fromPrediction(SignPrediction p) => RecognisedWord(
    text: p.word,
    confidence: p.confidence,
    alternatives: p.alternatives,
  );

  final String text;
  final double confidence;
  final List<String> alternatives;

  bool get isUnclear => confidence < SignPrediction.clearConfidence;

  RecognisedWord copyWith({String? text, double? confidence}) => RecognisedWord(
    text: text ?? this.text,
    confidence: confidence ?? this.confidence,
    alternatives: alternatives,
  );
}

/// The words recognised so far, passed from Live Translation (15) to
/// Review and Speak (31).
class RecognisedMessage {
  const RecognisedMessage(this.words);

  /// Builds a message from typed text; typed words count as fully certain.
  factory RecognisedMessage.fromText(String text) => RecognisedMessage([
    for (final w in text.split(RegExp(r'\s+')))
      if (w.isNotEmpty) RecognisedWord(text: w),
  ]);

  final List<RecognisedWord> words;

  bool get isEmpty => words.isEmpty;

  /// "HELLO HOW ARE YOU" -> "Hello how are you".
  String get sentence {
    final text = words.map((w) => w.text.toLowerCase()).join(' ');
    if (text.isEmpty) return text;
    final fixed = text.replaceAllMapped(
      RegExp(r'\bi\b'),
      (_) => 'I',
    ); // the pronoun
    return fixed[0].toUpperCase() + fixed.substring(1);
  }
}
