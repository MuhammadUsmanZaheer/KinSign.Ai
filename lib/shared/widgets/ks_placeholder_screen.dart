import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import 'ks_screen.dart';

/// Simple "coming soon" screen for parts of the app built in later flows.
class KsPlaceholderScreen extends StatelessWidget {
  const KsPlaceholderScreen({
    super.key,
    required this.title,
    required this.message,
    required this.icon,
    this.showBack = false,
  });

  final String title;
  final String message;
  final IconData icon;

  /// Shows a back button (for screens pushed over the tabs).
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return KsScreen(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      child: Column(
        children: [
          if (showBack)
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                tooltip: 'Back',
                onPressed: () => context.canPop()
                    ? context.pop()
                    : context.go(AppRoutes.dashboard),
                icon: const Icon(Icons.arrow_back, color: AppColors.brown),
              ),
            ),
          const Spacer(),
          Icon(icon, size: 64, color: AppColors.terracotta),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppText.nunito(
              26,
              weight: FontWeight.w800,
              color: AppColors.brown,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppText.nunito(15, color: AppColors.slate, height: 1.4),
          ),
          const Spacer(flex: 2),
        ],
      ),
    );
  }
}
