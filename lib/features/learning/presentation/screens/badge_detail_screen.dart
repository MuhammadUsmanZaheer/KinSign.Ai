import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/ks_screen.dart';
import '../../domain/learning_models.dart';
import '../providers/learning_providers.dart';
import '../widgets/learning_widgets.dart';
import 'course_levels_screen.dart' show showLearningMessage;

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July', //
  'August', 'September', 'October', 'November', 'December',
];

/// 18 Badge Detail.
class BadgeDetailScreen extends ConsumerWidget {
  const BadgeDetailScreen({super.key, required this.badgeId});

  final String badgeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final badge = ref.watch(badgesProvider).firstWhere((b) => b.id == badgeId);
    final date = ref.watch(learningProgressProvider).badges[badgeId];
    final dateText = date == null
        ? 'Locked'
        : '${date.day} ${_months[date.month - 1].substring(0, 3)} ${date.year}';
    final description = date == null
        ? '${badge.description}.'
        : '${badge.description} on ${_months[date.month - 1]} ${date.year}.';

    return KsScreen(
      padding: const EdgeInsets.fromLTRB(25, 40, 25, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Material(
                color: AppColors.fieldFill,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: AppColors.cardBorder),
                ),
                child: IconButton(
                  tooltip: 'Back',
                  constraints: const BoxConstraints.tightFor(
                    width: 45,
                    height: 45,
                  ),
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(
                    Icons.arrow_back,
                    color: AppColors.brownInter,
                  ),
                ),
              ),
              const SizedBox(width: 17),
              Expanded(
                child: Text(
                  'KinSign AI · BADGE DETAIL',
                  style: AppText.inter(
                    13.5,
                    weight: FontWeight.w600,
                    color: AppColors.brownInter,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 50),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 52, 20, 30),
            decoration: BoxDecoration(
              color: AppColors.fieldFill,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: _Medal(art: badge.art, unlocked: date != null),
                ),
                const SizedBox(height: 40),
                Semantics(
                  header: true,
                  child: Text(
                    badge.title,
                    textAlign: TextAlign.center,
                    style: AppText.inter(
                      21,
                      weight: FontWeight.w700,
                      color: AppColors.brownInter,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  badge.subtitle,
                  textAlign: TextAlign.center,
                  style: AppText.inter(15, color: AppColors.mutedInter),
                ),
                const SizedBox(height: 22),
                Container(
                  constraints: const BoxConstraints(minHeight: 125),
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                  decoration: BoxDecoration(
                    color: AppColors.editBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    description,
                    textAlign: TextAlign.center,
                    style: AppText.inter(
                      13.5,
                      color: AppColors.mutedInter,
                      height: 1.7,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Date Unlocked',
                            style: AppText.inter(
                              12.5,
                              color: AppColors.mutedInter,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            dateText,
                            style: AppText.inter(
                              15,
                              weight: FontWeight.w700,
                              color: AppColors.brownInter,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Rarity',
                          style: AppText.inter(
                            12.5,
                            color: AppColors.mutedInter,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 100,
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.successBg,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            badge.rarity,
                            style: AppText.inter(
                              13.5,
                              weight: FontWeight.w500,
                              color: AppColors.masteryBar,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          const Spacer(),
          Material(
            color: AppColors.terracotta,
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: date == null
                  ? null
                  : () {
                      Clipboard.setData(
                        ClipboardData(
                          text:
                              'I earned the "${badge.title}" badge on KinSign AI '
                              'while learning Pakistan Sign Language!',
                        ),
                      );
                      showLearningMessage(
                        context,
                        'Copied. Paste it anywhere to share.',
                      );
                    },
              child: SizedBox(
                height: 58,
                child: Center(
                  child: Text(
                    'Share Achievement',
                    style: AppText.inter(
                      16,
                      weight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Round medal with two ribbons and a tick.
class _Medal extends StatelessWidget {
  const _Medal({required this.art, required this.unlocked});

  final BadgeArt art;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: unlocked ? 'Badge medal, unlocked' : 'Badge medal, locked',
      excludeSemantics: true,
      child: SizedBox(
        width: 150,
        height: 158,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            const Positioned.fill(
              child: CustomPaint(painter: _RibbonPainter()),
            ),
            Container(
              width: 144,
              height: 144,
              decoration: const BoxDecoration(
                color: AppColors.medalOuter,
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(8),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.medalInner,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.medalOuter, width: 1.5),
                ),
                margin: const EdgeInsets.all(4),
                child: Center(
                  child: badgeSymbol(art, size: 46, color: AppColors.badgeText),
                ),
              ),
            ),
            if (unlocked)
              const Positioned(
                right: 2,
                top: 100,
                child: BadgeCheck(size: 38, color: AppColors.medalCheck),
              ),
          ],
        ),
      ),
    );
  }
}

class _RibbonPainter extends CustomPainter {
  const _RibbonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.medalOuter;
    final c = size.width / 2;
    for (final side in [-1, 1]) {
      canvas.save();
      canvas.translate(c + side * 24, 128);
      canvas.rotate(side * math.pi / 9);
      canvas.drawPath(
        Path()
          ..moveTo(-12, -10)
          ..lineTo(12, -10)
          ..lineTo(12, 26)
          ..lineTo(0, 18)
          ..lineTo(-12, 26)
          ..close(),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
