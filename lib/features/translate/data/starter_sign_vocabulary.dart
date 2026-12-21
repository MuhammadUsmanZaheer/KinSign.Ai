import '../../../core/constants/app_assets.dart';
import '../domain/sign_sequence.dart';

/// The words that have a PSL sign picture or clip so far.
///
/// TODO(signs): add the PSL sign clips to assets/sign_clips/ and list them
/// here. Every clip must be checked by a PSL signer: illustrations found
/// online often show ASL or BSL signs instead.
class StarterSignVocabulary implements SignVocabulary {
  const StarterSignVocabulary();

  static const Map<String, String> signs = {'hello': AppAssets.signHello};

  @override
  String? signFor(String word) => signs[word.toLowerCase()];
}
