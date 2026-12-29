import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/ks_screen.dart';
import '../../../translate/presentation/providers/translate_providers.dart';

/// 08 Dashboard: the Home tab.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(userFirstNameProvider);
    void openSos() => context.push(AppRoutes.sos);

    return KsScreen(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: brand + page name, SOS shortcut on the right.
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 14, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Wrap(
                      spacing: 14,
                      children: [
                        Text(AppConstants.appName, style: _header),
                        Text('DASHBOARD', style: _header),
                      ],
                    ),
                  ),
                ),
                Tooltip(
                  message: 'Emergency SOS',
                  child: Semantics(
                    button: true,
                    label: 'Emergency SOS',
                    excludeSemantics: true,
                    child: InkWell(
                      onTap: openSos,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Image.asset(AppAssets.sosGrid, width: 32),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(21, 8, 22, 0),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              children: [
                Text(
                  'HELLO, ${name.toUpperCase()}',
                  style: AppText.nunito(
                    33,
                    weight: FontWeight.w800,
                    color: AppColors.brown,
                    height: 1.2,
                  ),
                ),
                ExcludeSemantics(
                  child: Image.asset(AppAssets.wave, height: 27),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(30, 10, 22, 0),
            child: Text(
              'What would you like to do today?',
              style: AppText.nunito(15, color: AppColors.slate),
            ),
          ),
          const Spacer(flex: 3),
          const SizedBox(height: 28),
          _DashboardCard(
            color: AppColors.roleDeaf,
            title: 'Live Sign Translation',
            body: 'Translate hand gestures\nto speech & text instantly.',
            image: AppAssets.cardTranslate,
            imageSize: const Size(77, 67),
            imagePadding: const EdgeInsets.only(right: 37, bottom: 22),
            onTap: () => context.go(AppRoutes.translate),
          ),
          const Spacer(),
          const SizedBox(height: 24),
          _DashboardCard(
            color: AppColors.cardLearning,
            title: 'Learning Sign Language',
            titleLeft: 10,
            body: 'Interactive video modules &\npractice quizzes.',
            image: AppAssets.cardLearning,
            imageSize: const Size(87, 88),
            imagePadding: const EdgeInsets.only(right: 18, bottom: 16),
            onTap: () => context.go(AppRoutes.learn),
          ),
          const Spacer(),
          const SizedBox(height: 24),
          _DashboardCard(
            color: AppColors.cardSos,
            title: 'Emergency SOS',
            titleLeft: 46,
            body: 'Quick alert to your saved\nguardians.',
            italic: true,
            image: AppAssets.cardSos,
            imageSize: const Size(87, 87),
            imagePadding: const EdgeInsets.only(right: 18, bottom: 11),
            onTap: openSos,
          ),
          const Spacer(),
        ],
      ),
    );
  }

  static final TextStyle _header = AppText.nunito(
    16,
    weight: FontWeight.w500,
    color: AppColors.headerNavy,
  );
}

class _DashboardCard extends StatelessWidget {
  const _DashboardCard({
    required this.color,
    required this.title,
    required this.body,
    required this.image,
    required this.imageSize,
    required this.imagePadding,
    required this.onTap,
    this.titleLeft = 14,
    this.italic = false,
  });

  final Color color;
  final String title;
  final String body;
  final String image;
  final Size imageSize;
  final EdgeInsets imagePadding;
  final VoidCallback onTap;
  final double titleLeft;
  final bool italic;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Semantics(
        button: true,
        label: '$title. ${body.replaceAll('\n', ' ')}',
        excludeSemantics: true,
        child: Material(
          color: color,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 155),
              child: Padding(
                padding: EdgeInsets.fromLTRB(titleLeft, 22, 0, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Text(
                        title,
                        style: AppText.nunito(
                          24,
                          weight: FontWeight.w800,
                          color: AppColors.ink,
                          height: 1.25,
                        ),
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8, bottom: 18),
                            child: Text(
                              body,
                              textAlign: TextAlign.center,
                              style:
                                  AppText.nunito(
                                    15,
                                    color: AppColors.ink,
                                    height: 2.3,
                                  ).copyWith(
                                    fontStyle: italic ? FontStyle.italic : null,
                                  ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: imagePadding,
                          child: Image.asset(
                            image,
                            width: imageSize.width,
                            height: imageSize.height,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
