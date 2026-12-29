import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/user_role.dart';
import '../../features/auth/presentation/providers/session_provider.dart';
import '../../features/auth/presentation/screens/create_account_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/select_role_screen.dart';
import '../../features/auth/presentation/screens/sign_in_screen.dart';
import '../../features/contacts/presentation/screens/guardian_setup_screen.dart';
import '../../features/home/presentation/screens/guardian_home_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/home/presentation/screens/main_shell.dart';
import '../../features/learning/domain/learning_models.dart';
import '../../features/learning/presentation/screens/badge_detail_screen.dart';
import '../../features/learning/presentation/screens/course_levels_screen.dart';
import '../../features/learning/presentation/screens/learn_screen.dart';
import '../../features/learning/presentation/screens/lesson_screen.dart';
import '../../features/learning/presentation/screens/practice_result_screen.dart';
import '../../features/learning/presentation/screens/progress_screen.dart';
import '../../features/learning/presentation/screens/quiz_result_screen.dart';
import '../../features/learning/presentation/screens/quiz_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/onboarding/presentation/screens/welcome_screen.dart';
import '../../features/profile_settings/presentation/screens/app_settings_screen.dart';
import '../../features/profile_settings/presentation/screens/consent_screen.dart';
import '../../features/profile_settings/presentation/screens/edit_profile_screen.dart';
import '../../features/profile_settings/presentation/screens/learning_history_screen.dart';
import '../../features/profile_settings/presentation/screens/profile_screen.dart';
import '../../features/sos/presentation/screens/activate_sos_screen.dart';
import '../../features/sos/presentation/screens/live_location_screen.dart';
import '../../features/sos/presentation/screens/sos_sending_screen.dart';
import '../../features/sos/presentation/screens/sos_settings_screen.dart';
import '../../features/sos/presentation/screens/sos_setup_screen.dart';
import '../../features/translate/domain/recognised_message.dart';
import '../../features/translate/presentation/screens/face_to_face_screen.dart';
import '../../features/translate/presentation/screens/live_translation_screen.dart';
import '../../features/translate/presentation/screens/review_speak_screen.dart';
import '../../features/translate/presentation/screens/text_to_sign_screen.dart';
import 'app_routes.dart';

export 'app_routes.dart';

/// Provides the app's [GoRouter].
///
/// Start: a user saved on the phone opens Home (Guardian Home for
/// guardians); otherwise the app opens Welcome. Log Out clears it.
///
/// Flow 1 (see docs): Welcome -> Onboarding x3 -> Sign In
///   Sign In -> Forgot Password | Create Account | Dashboard
///   Create Account -> Select Role
///   Select Role (Deaf/Mute) -> Consent -> SOS Setup -> Guardian Setup -> Dashboard
///   Select Role (Guardian)  -> Guardian Home
///
/// Flow 2: the Dashboard opens a shell with a bottom bar:
///   Home (08) | Translate (15/29) | Text to Sign (22) | Learn | Profile
///   15 -> Translate to Speech -> Review & Speak (31)
///   22 -> Face-to-face (30)
///   Dashboard SOS card / icon -> 21 Activate SOS (Flow 4)
/// Pages pushed from the tabs (31, 30, SOS) cover the bottom bar.
///
/// Flow 3: Learn tab (14) -> course (32) -> lesson (16) -> AI practice (33)
///   16 -> Next Lesson -> next 16, or the level quiz (20) after the last
///   20 -> 34 Quiz Result -> 19 Progress -> 18 Badge Detail
///
/// Flow 4: 21 Activate SOS -> swipe up -> 26 SOS Sending (5 s, Cancel -> 21)
///   26 -> sent -> 27 Live Location -> I'm Safe -> Dashboard
///   21 -> Manage contacts -> 17 SOS Settings -> Save -> back
///   28 Guardian Home -> View Location -> 27 (guardian mode)
final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: _startLocation(ref),
    routes: [
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.createAccount,
        builder: (context, state) => const CreateAccountScreen(),
      ),
      GoRoute(
        path: AppRoutes.selectRole,
        builder: (context, state) => const SelectRoleScreen(),
      ),
      GoRoute(
        path: AppRoutes.consent,
        builder: (context, state) => const ConsentScreen(),
      ),
      GoRoute(
        path: AppRoutes.sosSetup,
        builder: (context, state) => const SosSetupScreen(),
      ),
      GoRoute(
        path: AppRoutes.guardianSetup,
        builder: (context, state) => const GuardianSetupScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(navigationShell: shell),
        branches: [
          _tab(AppRoutes.dashboard, const HomeScreen()),
          _tab(AppRoutes.translate, const LiveTranslationScreen()),
          _tab(AppRoutes.textToSign, const TextToSignScreen()),
          _tab(AppRoutes.learn, const LearnScreen()),
          _tab(AppRoutes.profile, const ProfileScreen()),
        ],
      ),
      GoRoute(
        path: AppRoutes.reviewSpeak,
        builder: (context, state) =>
            ReviewSpeakScreen(message: state.extra as RecognisedMessage?),
      ),
      GoRoute(
        path: AppRoutes.faceToFace,
        builder: (context, state) => const FaceToFaceScreen(),
      ),
      GoRoute(
        path: AppRoutes.course,
        builder: (context, state) =>
            CourseLevelsScreen(courseId: state.pathParameters['courseId']!),
      ),
      GoRoute(
        path: AppRoutes.lesson,
        builder: (context, state) => LessonScreen(
          // A new key per lesson so "Next Lesson" starts fresh.
          key: ValueKey(state.pathParameters['lessonId']),
          courseId: state.pathParameters['courseId']!,
          lessonId: state.pathParameters['lessonId']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.practice,
        builder: (context, state) => PracticeResultScreen(
          courseId: state.pathParameters['courseId']!,
          lessonId: state.pathParameters['lessonId']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.quiz,
        builder: (context, state) =>
            QuizScreen(courseId: state.pathParameters['courseId']!),
      ),
      GoRoute(
        path: AppRoutes.quizResult,
        builder: (context, state) => QuizResultScreen(
          courseId: state.pathParameters['courseId']!,
          result: state.extra as QuizResult?,
        ),
      ),
      GoRoute(
        path: AppRoutes.learningProgress,
        builder: (context, state) => const ProgressScreen(),
      ),
      GoRoute(
        path: AppRoutes.badge,
        builder: (context, state) =>
            BadgeDetailScreen(badgeId: state.pathParameters['badgeId']!),
      ),
      GoRoute(
        path: AppRoutes.sos,
        builder: (context, state) => const ActivateSosScreen(),
      ),
      GoRoute(
        path: AppRoutes.sosSending,
        builder: (context, state) => const SosSendingScreen(),
      ),
      GoRoute(
        path: AppRoutes.sosLive,
        builder: (context, state) => const LiveLocationScreen(),
      ),
      GoRoute(
        path: AppRoutes.sosSettings,
        builder: (context, state) => const SosSettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.guardianAlert,
        builder: (context, state) =>
            LiveLocationScreen(alertId: state.pathParameters['alertId']),
      ),
      GoRoute(
        path: AppRoutes.guardianHome,
        builder: (context, state) => const GuardianHomeScreen(),
      ),
      // Flow 5: Profile and Settings
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (context, state) => EditProfileScreen(
          showHelp: state.uri.queryParameters['section'] == 'help',
        ),
      ),
      GoRoute(
        path: AppRoutes.learningHistory,
        builder: (context, state) => const LearningHistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.appSettings,
        builder: (context, state) => const AppSettingsScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

/// Where the app opens: Home when a signed-in user was saved on the phone
/// (Guardian Home for guardians), otherwise Welcome.
String _startLocation(Ref ref) {
  final user = ref.read(sessionProvider);
  if (!ref.read(sessionProvider.notifier).restored || user == null) {
    return AppRoutes.welcome;
  }
  return user.role == UserRole.guardian
      ? AppRoutes.guardianHome
      : AppRoutes.dashboard;
}

StatefulShellBranch _tab(String path, Widget screen) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (context, state) => screen)],
);
