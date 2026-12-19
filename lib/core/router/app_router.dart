import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/create_account_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/select_role_screen.dart';
import '../../features/auth/presentation/screens/sign_in_screen.dart';
import '../../features/contacts/presentation/screens/guardian_setup_screen.dart';
import '../../features/home/presentation/guardian_home_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/onboarding/presentation/screens/welcome_screen.dart';
import '../../features/profile_settings/presentation/screens/consent_screen.dart';
import '../../features/sos/presentation/screens/sos_setup_screen.dart';
import 'app_routes.dart';

export 'app_routes.dart';

/// Provides the app's [GoRouter].
///
/// Flow 1 (see docs): Welcome -> Onboarding x3 -> Sign In
///   Sign In -> Forgot Password | Create Account | Dashboard
///   Create Account -> Select Role
///   Select Role (Deaf/Mute) -> Consent -> SOS Setup -> Guardian Setup -> Dashboard
///   Select Role (Guardian)  -> Guardian Home
final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.welcome,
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
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.guardianHome,
        builder: (context, state) => const GuardianHomeScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
