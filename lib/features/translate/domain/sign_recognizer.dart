import 'sign_prediction.dart';

/// Turns camera frames into signs.
///
/// The real version will use the camera package, MediaPipe hand landmarks and
/// the TFLite model in assets/models/. Screens only depend on this interface.
abstract interface class SignRecognizer {
  /// Starts recognising. Emits one prediction per sign the user makes, until
  /// [stop] is called.
  Stream<SignPrediction> start();

  /// Stops recognising and releases the camera.
  Future<void> stop();
}
