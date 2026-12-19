/// Turns the hearing person's speech into text (live captions).
abstract interface class SpeechToText {
  /// Starts listening. Emits the transcript so far, growing as the person
  /// speaks, until [stop] is called.
  Stream<String> listen({String locale = 'en-PK'});

  /// Stops listening.
  Future<void> stop();
}

/// Reads text aloud for the hearing person.
abstract interface class TextToSpeech {
  /// Speaks [text]; completes when it has finished speaking.
  Future<void> speak(String text, {String locale = 'en-PK'});

  /// Stops speaking.
  Future<void> stop();
}
