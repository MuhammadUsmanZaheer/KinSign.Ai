import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/ks_button.dart';
import '../../../../shared/widgets/ks_screen.dart';
import '../../../translate/presentation/widgets/translate_widgets.dart';
import '../../domain/learning_models.dart';
import '../providers/learning_providers.dart';
import '../widgets/learning_widgets.dart';

/// 34 Quiz Result: score, any new badge and a review of each answer.
class QuizResultScreen extends ConsumerWidget {
  const QuizResultScreen({super.key, required this.courseId, this.result});

  final String courseId;

  /// The attempt to show; defaults to the latest one for the course.
  final QuizResult? result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final course = ref
        .watch(coursesProvider)
        .firstWhere((c) => c.id == courseId);
    final r = result ?? ref.watch(learningProgressProvider).lastQuiz[courseId];
    final badges = ref.watch(badgesProvider);

    return KsScreen(
      bottom: Padding(
        padding: const EdgeInsets.fromLTRB(21, 10, 20, 28),
        child: Row(
          children: [
            Expanded(
              child: KsButton(
                label: 'RETAKE QUIZ',
                onPressed: () =>
                    context.pushReplacement(AppRoutes.quizPath(courseId)),
                color: AppColors.toggleOff,
                height: 56,
                radius: 28,
                textStyle: AppText.outfit(
                  16,
                  weight: FontWeight.w700,
                  color: AppColors.brownDeep,
                ),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: KsButton(
                label: 'CONTINUE',
                onPressed: () => context.push(AppRoutes.learningProgress),
                color: AppColors.peach,
                height: 56,
                radius: 28,
                textStyle: AppText.outfit(
                  16,
                  weight: FontWeight.w700,
                  color: AppColors.brownDeep,
                ),
              ),
            ),
          ],
        ),
      ),
      padding: const EdgeInsets.only(bottom: 16),
      child: r == null
          ? Center(
              child: Text(
                'No quiz result yet.',
                style: AppText.outfit(16, color: AppColors.mutedOutfit),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const TranslateHeader(
                  section: 'QUIZ',
                  look: TranslateLook.outfit,
                  showLogo: false,
                ),
                const SizedBox(height: 18),
                Semantics(
                  header: true,
                  child: Text(
                    'Quiz Complete!',
                    textAlign: TextAlign.center,
                    style: AppText.outfit(
                      26,
                      weight: FontWeight.w800,
                      color: AppColors.brownDeep,
                    ),
                  ),
                ),
                Text(
                  '${course.topic} · Level 1',
                  textAlign: TextAlign.center,
                  style: AppText.courier(13),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 21),
                  child: _ScoreCard(result: r),
                ),
                for (final id in r.newBadgeIds)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(21, 14, 21, 0),
                    child: _NewBadgeRow(
                      badge: badges.firstWhere((b) => b.id == id),
                      onView: () => context.push(AppRoutes.badgePath(id)),
                    ),
                  ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 21),
                  child: Text(
                    'Your answers',
                    style: AppText.outfit(
                      16,
                      weight: FontWeight.w700,
                      color: AppColors.brownDeep,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < r.total; i++)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(21, 0, 21, 7),
                    child: _AnswerRow(
                      number: i + 1,
                      question: course.quiz[i],
                      chosen: r.chosen[i],
                      correct: r.correct[i],
                    ),
                  ),
              ],
            ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.result});

  final QuizResult result;

  @override
  Widget build(BuildContext context) {
    final r = result;
    final percent = (r.ratio * 100).round();
    return Container(
      padding: const EdgeInsets.fromLTRB(23, 24, 18, 24),
      decoration: BoxDecoration(
        color: AppColors.resultBg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Semantics(
        label:
            '${r.score} of ${r.total} correct, $percent percent. '
            '${r.passed ? 'Passed' : 'Not passed yet'}',
        excludeSemantics: true,
        child: Row(
          children: [
            ProgressRing(
              value: r.ratio,
              size: 104,
              stroke: 10,
              color: r.passed ? AppColors.success : AppColors.terracotta,
              track: AppColors.cream,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${r.score}/${r.total}',
                    style: AppText.outfit(
                      27,
                      weight: FontWeight.w700,
                      color: AppColors.brownDeep,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    '$percent%',
                    style: AppText.outfit(11, color: AppColors.mutedOutfit),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.passed ? 'Great job!' : 'Keep practising',
                    style: AppText.outfit(
                      22,
                      weight: FontWeight.w800,
                      color: AppColors.brownDeep,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    r.passed
                        ? 'You passed. +${r.points} points added to your progress.'
                        : 'You need 70% to pass. +${r.points} points added to your progress.',
                    style: AppText.outfit(
                      13,
                      color: AppColors.mutedOutfit,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NewBadgeRow extends StatelessWidget {
  const _NewBadgeRow({required this.badge, required this.onView});

  final LearningBadge badge;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 6, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.badgeBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: badgeSymbol(
                badge.art,
                size: 22,
                color: AppColors.badgeText,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SpacedLabel(
                  'NEW BADGE',
                  outfit: true,
                  size: 11,
                  spacing: 1,
                ),
                Text(
                  badge.title,
                  style: AppText.outfit(
                    16,
                    weight: FontWeight.w700,
                    color: AppColors.brownDeep,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onView,
            child: Semantics(
              label: 'View ${badge.title} badge',
              excludeSemantics: true,
              child: Text(
                'View',
                style: AppText.outfit(
                  14,
                  weight: FontWeight.w700,
                  color: AppColors.badgeText,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnswerRow extends StatelessWidget {
  const _AnswerRow({
    required this.number,
    required this.question,
    required this.chosen,
    required this.correct,
  });

  final int number;
  final QuizQuestion question;
  final int chosen;
  final bool correct;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 38),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      decoration: BoxDecoration(
        color: correct ? AppColors.successBg : AppColors.badgeBg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Q$number · ${question.answer}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  if (!correct)
                    TextSpan(
                      text: ' (you chose ${question.options[chosen]})',
                      style: const TextStyle(color: AppColors.mutedOutfit),
                    ),
                ],
              ),
              style: AppText.outfit(15, color: AppColors.brownDeep),
            ),
          ),
          Text(
            correct ? 'Correct' : 'Wrong',
            style: AppText.outfit(
              12,
              weight: FontWeight.w700,
              color: correct ? AppColors.liveDot : AppColors.badgeText,
            ),
          ),
        ],
      ),
    );
  }
}
