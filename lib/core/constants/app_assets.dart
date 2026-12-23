/// Asset paths. Keep in sync with pubspec.yaml.
abstract final class AppAssets {
  static const String _onboarding = 'assets/images/onboarding';
  static const String _auth = 'assets/images/auth';

  static const String welcomeIllustration =
      '$_onboarding/welcome_illustration.png';
  static const String welcomeSparkle = '$_onboarding/welcome_sparkle.png';
  static const String onboarding1 = '$_onboarding/onboarding_1.png';
  static const String onboarding2 = '$_onboarding/onboarding_2.png';
  static const String onboarding3 = '$_onboarding/onboarding_3.png';

  static const String roleDeaf = '$_auth/role_deaf.png';
  static const String roleMute = '$_auth/role_mute.png';
  static const String roleGuardian = '$_auth/role_guardian.png';
  static const String mascotBear = '$_auth/mascot_bear.png';
  static const String mascotYellow = '$_auth/mascot_yellow.png';

  // Flow 2
  static const String _home = 'assets/images/home';
  static const String _translate = 'assets/images/translate';

  static const String sosGrid = '$_home/sos_grid.png';
  static const String wave = '$_home/wave.png';
  static const String cardTranslate = '$_home/card_translate.png';
  static const String cardLearning = '$_home/card_learning.png';
  static const String cardSos = '$_home/card_sos.png';
  static const String navHome = '$_home/nav_home.png';
  static const String navVoice = '$_home/nav_voice.png';
  static const String navText = '$_home/nav_text.png';
  static const String navLearn = '$_home/nav_learn.png';
  static const String navProfile = '$_home/nav_profile.png';

  static const String translateHands = '$_translate/hands.png';
  static const String avatarFrame = '$_translate/avatar_frame.png';
  static const String signHello = '$_translate/sign_hello.png';

  // Flow 3
  static const String _learning = 'assets/images/learning';
  static const String quizFrame = '$_learning/quiz_frame.png';
  static const String quizSignLetterA = '$_learning/quiz_sign_letter_a.png';

  // Flow 4
  static const String sosSiren = 'assets/images/sos/siren.png';

  // Flow 5
  /// Demo user's photo (cropped from the 09 Profile design).
  static const String profileDemoPhoto = 'assets/images/profile/demo_photo.png';

  static const List<String> all = [
    profileDemoPhoto,
    sosSiren,
    quizFrame,
    quizSignLetterA,
    sosGrid,
    wave,
    cardTranslate,
    cardLearning,
    cardSos,
    navHome,
    navVoice,
    navText,
    navLearn,
    navProfile,
    translateHands,
    avatarFrame,
    signHello,
    welcomeIllustration,
    welcomeSparkle,
    onboarding1,
    onboarding2,
    onboarding3,
    roleDeaf,
    roleMute,
    roleGuardian,
    mascotBear,
    mascotYellow,
  ];
}
