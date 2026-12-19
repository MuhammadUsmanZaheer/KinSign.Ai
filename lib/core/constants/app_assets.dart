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

  static const List<String> all = [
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
