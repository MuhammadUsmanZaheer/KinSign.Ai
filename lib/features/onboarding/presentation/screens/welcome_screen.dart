import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/ks_button.dart';
import '../../../../shared/widgets/ks_screen.dart';

/// 01 Welcome. "Let's Get Started" -> 02 Onboarding 1.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return KsScreen(
      background: AppColors.creamWelcome,
      padding: const EdgeInsets.symmetric(horizontal: 29),
      child: Column(
        children: [
          const SizedBox(height: 30),
          Text(
            'YOUR HANDS. YOUR VOICE.',
            style: AppText.nunito(
              10,
              weight: FontWeight.w800,
              color: AppColors.tagline,
              letterSpacing: 2.25,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'KinSign AI',
            style: AppText.nunito(
              40,
              weight: FontWeight.w800,
              height: 1.1,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Your friendly sign language companion',
            textAlign: TextAlign.center,
            style: AppText.nunito(14.4, color: AppColors.muted),
          ),
          const Spacer(flex: 58),
          Image.asset(
            AppAssets.welcomeIllustration,
            width: 324,
            height: 319,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 23),
          Image.asset(AppAssets.welcomeSparkle, width: 58, height: 15.5),
          const SizedBox(height: 1),
          Text(
            'Small signs.\nBig connections.',
            textAlign: TextAlign.center,
            style: AppText.nunito(27.6, weight: FontWeight.w800, height: 1.22),
          ),
          const SizedBox(height: 12),
          Text(
            'Learn at your pace, with a little AI help.',
            textAlign: TextAlign.center,
            style: AppText.nunito(14, color: AppColors.muted),
          ),
          const Spacer(flex: 42),
          KsButton(
            label: "Let's Get Started",
            onPressed: () => context.go(AppRoutes.onboarding),
            color: AppColors.peachWelcome,
            height: 60.5,
            radius: 30.25,
            textStyle: AppText.nunito(18.5, weight: FontWeight.w800),
          ),
          const SizedBox(height: 18),
          Text(
            'A little practice. A world of connection.',
            textAlign: TextAlign.center,
            style: AppText.nunito(11.2, color: AppColors.muted),
          ),
          const SizedBox(height: 3),
        ],
      ),
    );
  }
}
