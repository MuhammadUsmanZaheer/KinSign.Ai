import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/ks_button.dart';
import '../../../../shared/widgets/ks_screen.dart';
import '../../../../shared/widgets/link_text.dart';
import '../../../../shared/widgets/page_dots.dart';

/// 02-04 Onboarding. Swipe or "Next" moves on; the last "Next" and every
/// "Skip" go to 05 Sign In.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next(int page) {
    if (page >= 2) {
      _finish();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _finish() => context.go(AppRoutes.signIn);

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.cream,
        body: SafeArea(
          child: PageView(
            controller: _controller,
            children: [
              _OnboardingPage1(onNext: () => _next(0), onSkip: _finish),
              _OnboardingPage2(onNext: () => _next(1), onSkip: _finish),
              _OnboardingPage3(onNext: () => _next(2), onSkip: _finish),
            ],
          ),
        ),
      ),
    );
  }
}

/// 02 Onboarding 1: "Bridge the Silence" (Nunito design).
class _OnboardingPage1 extends StatelessWidget {
  const _OnboardingPage1({required this.onNext, required this.onSkip});

  final VoidCallback onNext;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return KsFillScroll(
      padding: const EdgeInsets.symmetric(horizontal: 29),
      child: Column(
        children: [
          const SizedBox(height: 43),
          Text(
            'KinSign AI',
            style: AppText.nunito(
              24.6,
              weight: FontWeight.w800,
              height: 1.2,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            'A world of connection awaits',
            style: AppText.nunito(13.3, color: AppColors.slate),
          ),
          const Spacer(flex: 90),
          Image.asset(AppAssets.onboarding1, width: 293, height: 271),
          const Spacer(flex: 62),
          Text(
            'Bridge the Silence',
            textAlign: TextAlign.center,
            style: AppText.nunito(28.5, weight: FontWeight.w800, height: 1.2),
          ),
          const SizedBox(height: 8),
          Text(
            'Translate signs to speech and text\nin real time',
            textAlign: TextAlign.center,
            style: AppText.nunito(16.15, color: AppColors.muted, height: 1.55),
          ),
          const Spacer(flex: 36),
          const PageDots(
            count: 3,
            index: 0,
            activeColor: AppColors.dotSlateActive,
            inactiveColor: AppColors.dotSlateInactive,
            size: 8.5,
            spacing: 12.5,
          ),
          const SizedBox(height: 30),
          KsButton(
            label: 'Next',
            onPressed: onNext,
            color: AppColors.peach,
            height: 60.5,
            radius: 30.25,
            textStyle: AppText.nunito(17.5, weight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          TextLink(
            label: 'Skip',
            onTap: onSkip,
            style: AppText.nunito(
              14.25,
              weight: FontWeight.w700,
              color: AppColors.slate,
            ),
          ),
          const SizedBox(height: 0),
        ],
      ),
    );
  }
}

/// 03 Onboarding 2: "Empowering Deaf & Mute Users" (Inter design).
class _OnboardingPage2 extends StatelessWidget {
  const _OnboardingPage2({required this.onNext, required this.onSkip});

  final VoidCallback onNext;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return KsFillScroll(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: Column(
        children: [
          const SizedBox(height: 31.5),
          Text(
            'KinSign AI',
            style: AppText.inter(
              29.5,
              weight: FontWeight.w700,
              color: AppColors.brownDeep,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Empowering Communication',
            style: AppText.inter(
              13.2,
              color: AppColors.mutedDeep,
              letterSpacing: 0.15,
            ),
          ),
          const Spacer(flex: 86),
          Image.asset(AppAssets.onboarding2, width: 262.5, height: 240),
          const Spacer(flex: 58),
          Text(
            'Empowering Deaf\n& Mute Users',
            textAlign: TextAlign.center,
            style: AppText.inter(
              29.6,
              weight: FontWeight.w700,
              color: AppColors.brownDeep,
              height: 1.23,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 17),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 330),
            child: Text(
              'Translate real-time signs into speech and text, and master '
              'sign language through interactive e-learning modules.',
              textAlign: TextAlign.center,
              style: AppText.inter(
                14.15,
                color: AppColors.mutedDeep,
                height: 1.52,
                letterSpacing: 0.1,
              ),
            ),
          ),
          const Spacer(flex: 31),
          const PageDots(
            count: 3,
            index: 1,
            activeColor: AppColors.brownDeep,
            inactiveColor: AppColors.dotInactive,
            size: 8,
            spacing: 11,
          ),
          const SizedBox(height: 29.5),
          KsButton(
            label: 'Next',
            onPressed: onNext,
            color: AppColors.terracotta,
            height: 54,
            radius: 16,
            textStyle: AppText.inter(
              16,
              weight: FontWeight.w500,
              color: AppColors.brownDeep,
            ),
          ),
          const SizedBox(height: 24),
          TextLink(
            label: 'Skip',
            onTap: onSkip,
            style: AppText.inter(12.25, color: AppColors.mutedDeep),
          ),
          const SizedBox(height: 0),
        ],
      ),
    );
  }
}

/// 04 Onboarding 3: "Trusted Guardian & SOS Support" (Inter design).
class _OnboardingPage3 extends StatelessWidget {
  const _OnboardingPage3({required this.onNext, required this.onSkip});

  final VoidCallback onNext;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return KsFillScroll(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          const SizedBox(height: 22.5),
          Text(
            'KinSign AI',
            style: AppText.inter(
              27,
              weight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Safety & Support',
            style: AppText.inter(14.3, color: AppColors.mutedInter),
          ),
          const Spacer(flex: 74),
          Image.asset(AppAssets.onboarding3, width: 240.5, height: 214),
          const Spacer(flex: 70),
          Text(
            'Trusted Guardian & SOS\nSupport',
            textAlign: TextAlign.center,
            style: AppText.inter(
              27.8,
              weight: FontWeight.w600,
              height: 1.3,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 325),
            child: Text(
              'Stay protected with instant emergency SOS alerts, location '
              'sharing, and direct connection with your assigned guardians.',
              textAlign: TextAlign.center,
              style: AppText.inter(
                15.5,
                color: AppColors.mutedInter,
                height: 1.55,
                letterSpacing: 0.1,
              ),
            ),
          ),
          const Spacer(flex: 50),
          const PageDots(
            count: 3,
            index: 2,
            activeColor: AppColors.brownInter,
            inactiveColor: AppColors.dotInactive,
            size: 8.5,
            spacing: 12.5,
          ),
          const SizedBox(height: 32),
          KsButton(
            label: 'Next',
            onPressed: onNext,
            color: AppColors.terracotta,
            width: 208.5,
            height: 58.5,
            radius: 18,
            textStyle: AppText.inter(
              18,
              weight: FontWeight.w600,
              color: AppColors.brownDeep,
            ),
          ),
          const SizedBox(height: 19),
          TextLink(
            label: 'Skip',
            onTap: onSkip,
            style: AppText.inter(15, color: AppColors.mutedInter),
          ),
          const SizedBox(height: 6.5),
        ],
      ),
    );
  }
}
