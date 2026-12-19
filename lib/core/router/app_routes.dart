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

  // Placeholders for later flows
  static const String dashboard = '/dashboard'; // Flow 2
  static const String guardianHome = '/guardian-home'; // Flow 4
}
