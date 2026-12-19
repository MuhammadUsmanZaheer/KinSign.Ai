/// One step when showing text in sign language (screen 22).
sealed class SignStep {
  const SignStep();
}

/// A whole word that has its own PSL sign clip or picture.
class WordSign extends SignStep {
  const WordSign(this.word, this.asset);

  final String word;
  final String asset;
}

/// One letter of a word that is not in the vocabulary (fingerspelling).
class LetterSign extends SignStep {
  const LetterSign(this.letter, {required this.word, required this.index});

  final String letter;

  /// The word being spelled and this letter's position in it.
  final String word;
  final int index;
}

/// Looks up which words have a PSL sign.
abstract interface class SignVocabulary {
  /// Asset path of the sign for [word] (lower case), or null if unknown.
  String? signFor(String word);
}

/// Splits [text] into words: known words become one [WordSign]; unknown
/// words are fingerspelled letter by letter. Punctuation is ignored.
List<SignStep> toSignSteps(String text, SignVocabulary vocabulary) {
  final steps = <SignStep>[];
  for (final raw in text.split(RegExp(r'\s+'))) {
    final word = raw.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    if (word.isEmpty) continue;
    final asset = vocabulary.signFor(word);
    if (asset != null) {
      steps.add(WordSign(word, asset));
    } else {
      for (var i = 0; i < word.length; i++) {
        steps.add(LetterSign(word[i].toUpperCase(), word: word, index: i));
      }
    }
  }
  return steps;
}
