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
  static const String learn = '/learn'; // 14 E-Learning Modules
  static const String profile = '/profile'; // Flow 5 placeholder

  // Flow 2: full-screen pages opened from the tabs
  static const String reviewSpeak = '/review-speak'; // 31
  static const String faceToFace = '/face-to-face'; // 30

  // Flow 3: learning pages opened from the Learn tab (cover the bottom bar)
  static const String course = '/course/:courseId'; // 32
  static const String lesson = '/course/:courseId/lesson/:lessonId'; // 16
  static const String practice =
      '/course/:courseId/lesson/:lessonId/practice'; // 33
  static const String quiz = '/course/:courseId/quiz'; // 20
  static const String quizResult = '/course/:courseId/quiz/result'; // 34
  static const String learningProgress = '/learning-progress'; // 19
  static const String badge = '/badge/:badgeId'; // 18

  static String coursePath(String courseId) => '/course/$courseId';
  static String lessonPath(String courseId, String lessonId) =>
      '/course/$courseId/lesson/$lessonId';
  static String practicePath(String courseId, String lessonId) =>
      '${lessonPath(courseId, lessonId)}/practice';
  static String quizPath(String courseId) => '/course/$courseId/quiz';
  static String quizResultPath(String courseId) =>
      '/course/$courseId/quiz/result';
  static String badgePath(String badgeId) => '/badge/$badgeId';

  // Flow 4: Emergency SOS
  static const String sos = '/sos'; // 21 Activate SOS
  static const String sosSending = '/sos/sending'; // 26
  static const String sosLive = '/sos/live'; // 27 (user)
  static const String sosSettings = '/sos/settings'; // 17
  static const String guardianHome = '/guardian-home'; // 28
  static const String guardianAlert =
      '/guardian/alert/:alertId'; // 27 (guardian)

  static String guardianAlertPath(String alertId) => '/guardian/alert/$alertId';

  // Flow 5: Profile and Settings (pages pushed over the Profile tab)
  static const String editProfile = '/edit-profile'; // 11
  static const String learningHistory = '/learning-history'; // 10
  static const String appSettings = '/app-settings'; // 12

  /// 11 scrolled to its Help & Support section.
  static const String helpSupport = '/edit-profile?section=help';
}
