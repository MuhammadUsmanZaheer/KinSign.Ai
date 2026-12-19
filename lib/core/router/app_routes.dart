/// Route paths used across the app.
abstract final class AppRoutes {
  // Flow 1: start, sign-up and setup
  static const String welcome = '/welcome';
  static const String onboarding = '/onboarding';
  static const String signIn = '/sign-in';
  static const String forgotPassword = '/forgot-password';
  static const String createAccount = '/create-account';
  static const String selectRole = '/select-role';
  static const String consent = '/consent';
  static const String sosSetup = '/sos-setup';
  static const String guardianSetup = '/guardian-setup';

  // Flow 2: main shell tabs (bottom navigation bar)
  static const String dashboard = '/dashboard'; // 08 Home
  static const String translate = '/translate'; // 15 / 29 Live Translation
  static const String textToSign = '/text-to-sign'; // 22
  static const String learn = '/learn'; // Flow 3 placeholder
  static const String profile = '/profile'; // Flow 5 placeholder

  // Flow 2: full-screen pages opened from the tabs
  static const String reviewSpeak = '/review-speak'; // 31
  static const String faceToFace = '/face-to-face'; // 30

  // Placeholders for later flows
  static const String sos = '/sos'; // Flow 4
  static const String guardianHome = '/guardian-home'; // Flow 4
}
