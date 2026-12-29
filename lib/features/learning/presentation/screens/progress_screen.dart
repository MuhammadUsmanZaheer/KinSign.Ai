import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/ks_screen.dart';
import '../../domain/learning_models.dart';
import '../../domain/learning_progress.dart';
import '../providers/learning_providers.dart';
import '../widgets/learning_widgets.dart';
import 'course_levels_screen.dart' show showLearningMessage;
import 'learn_screen.dart' show currentCourse;

/// 19 Progress and Badges: course mastery cards and the badge grid.
class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  PageController? _pages;
  double _fraction = 0;
  int _page = 0;

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  PageController _controllerFor(double width) {
    final fraction = ((315 + 13) / width).clamp(0.5, 1.0);
    if (_pages == null || _fraction != fraction) {
      _pages?.dispose();
      _fraction = fraction;
      _pages = PageController(viewportFraction: fraction, initialPage: _page);
    }
    return _pages!;
  }

  @override
  Widget build(BuildContext context) {
    final courses = ref.watch(coursesProvider);
    final badges = ref.watch(badgesProvider);
    final p = ref.watch(learningProgressProvider);
    final current = currentCourse(courses, p);
    // Suggested course first.
    final ordered = [current, ...courses.where((c) => c.id != current.id)];
    final unlocked = badges.where((b) => p.hasBadge(b.id)).length;
    final pages = _controllerFor(MediaQuery.sizeOf(context).width - 25);

    return KsScreen(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 25, 0),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Back',
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(
                    Icons.chevron_left,
                    size: 32,
                    color: AppColors.brownDeep,
                  ),
                ),
                Expanded(
                  child: Text(
                    'KinSign AI',
                    style: AppText.inter(
                      17,
                      weight: FontWeight.w500,
                      color: AppColors.brownDeep,
                    ),
                  ),
                ),
                const SpacedLabel('YOUR JOURNEY', size: 11.5, spacing: 2.2),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Semantics(
              header: true,
              child: Text(
                'Learning Progress\n& Achievements',
                style: AppText.inter(
                  28,
                  weight: FontWeight.w700,
                  color: AppColors.brownDeep,
                  height: 1.22,
                  letterSpacing: -0.3,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Text(
              'Track your skills and milestones!',
              style: AppText.inter(15.5, color: AppColors.mutedDeep),
            ),
          ),
          const SizedBox(height: 20),
          _SectionHeader(
            title: 'Your Course Mastery',
            trailing: Text(
              '${courses.length} courses',
              style: AppText.inter(13, color: AppColors.mutedDeep),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 190,
            child: PageView.builder(
              controller: pages,
              padEnds: false,
              itemCount: ordered.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, i) {
                final course = ordered[i];
                return Padding(
                  padding: EdgeInsets.only(left: i == 0 ? 25 : 0, right: 13),
                  child: _MasteryCard(
                    course: course,
                    color: masteryColor(i),
                    progress: p,
                    featured: i == 0,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < ordered.length; i++)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _page ? 19 : 5.5,
                  height: 5.5,
                  decoration: BoxDecoration(
                    color: i == _page ? AppColors.rust : AppColors.fieldBorder,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 33),
          _SectionHeader(
            title: 'Achievement Badges',
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.chipBg,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Text(
                '$unlocked / ${badges.length}',
                semanticsLabel: '$unlocked of ${badges.length} badges unlocked',
                style: AppText.inter(
                  12,
                  weight: FontWeight.w600,
                  color: AppColors.brownDeep,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Text(
              'Little wins. Lasting skills.',
              style: AppText.inter(13, color: AppColors.mutedDeep),
            ),
          ),
          const SizedBox(height: 20),
          for (var row = 0; row < badges.length; row += 2)
            Padding(
              padding: const EdgeInsets.fromLTRB(25, 0, 25, 13),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = row; i < row + 2; i++) ...[
                      if (i > row) const SizedBox(width: 14),
                      Expanded(
                        child: i < badges.length
                            ? _BadgeCard(
                                badge: badges[i],
                                unlocked: p.hasBadge(badges[i].id),
                              )
                            : const SizedBox(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.trailing});

  final String title;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: AppText.inter(
                  20,
                  weight: FontWeight.w600,
                  color: AppColors.brownDeep,
                ),
              ),
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

class _MasteryCard extends StatelessWidget {
  const _MasteryCard({
    required this.course,
    required this.color,
    required this.progress,
    required this.featured,
  });

  final Course course;
  final Color color;
  final LearningProgress progress;

  /// The suggested course shows the ring and the resume button.
  final bool featured;

  @override
  Widget build(BuildContext context) {
    final p = progress;
    final percent = p.percent(course);
    final next = p.nextLesson(course);
    final title = Text(
      course.title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: AppText.inter(
        21,
        weight: FontWeight.w500,
        color: AppColors.brownDeep,
        height: 1.25,
      ),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(19, 22, 19, 17),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
      ),
      child: featured
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SpacedLabel(course.category, size: 11, spacing: 2),
                            const SizedBox(height: 8),
                            title,
                            const Spacer(),
                            Text(
                              '${p.doneCount(course)} of ${course.lessons.length} lessons complete',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.inter(
                                12,
                                color: AppColors.mutedDeep,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Semantics(
                        label: '$percent percent complete',
                        excludeSemantics: true,
                        child: ProgressRing(
                          value: p.ratio(course),
                          size: 64,
                          stroke: 4.5,
                          color: AppColors.rust,
                          track: AppColors.toggleOff,
                          child: Text(
                            '$percent%',
                            style: AppText.inter(
                              16,
                              weight: FontWeight.w600,
                              color: AppColors.brownDeep,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ArrowButton(
                  label: next == null
                      ? 'REVIEW COURSE'
                      : (p.doneCount(course) == 0
                            ? 'START LESSON'
                            : 'RESUME LESSON'),
                  centered: false,
                  onPressed: () => context.push(
                    AppRoutes.lessonPath(
                      course.id,
                      (next ?? course.lessons.first).id,
                    ),
                  ),
                  color: AppColors.rust,
                  radius: 20,
                  textStyle: AppText.inter(
                    12,
                    weight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 1.8,
                  ),
                ),
              ],
            )
          : Semantics(
              button: true,
              label: '${course.plainTitle}, $percent percent complete',
              excludeSemantics: true,
              child: GestureDetector(
                onTap: () => context.push(AppRoutes.coursePath(course.id)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SpacedLabel(
                      course.category,
                      size: 11,
                      spacing: 2,
                      color: AppColors.masteryBar,
                    ),
                    const SizedBox(height: 8),
                    title,
                    const Spacer(),
                    Text(
                      '$percent% complete',
                      style: AppText.inter(
                        13,
                        weight: FontWeight.w500,
                        color: AppColors.brownDeep,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: p.ratio(course),
                        minHeight: 7,
                        color: AppColors.masteryBar,
                        backgroundColor: AppColors.fieldFill,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _BadgeCard extends StatelessWidget {
  const _BadgeCard({required this.badge, required this.unlocked});

  final LearningBadge badge;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.mutedLocked;
    return Semantics(
      button: true,
      label:
          '${badge.title}, ${badge.subtitle}, ${unlocked ? 'unlocked' : 'locked'}',
      excludeSemantics: true,
      child: Material(
        color: unlocked ? AppColors.fieldFill : AppColors.badgeLockedBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: unlocked ? AppColors.cardBorder : AppColors.lineLight,
            width: 1.2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: unlocked
              ? () => context.push(AppRoutes.badgePath(badge.id))
              : () =>
                    showLearningMessage(context, 'Locked: ${badge.subtitle}.'),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 120),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 14, 8, 14),
              child: Column(
                children: [
                  SizedBox(
                    width: 54,
                    height: 50,
                    child: Stack(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: unlocked
                                ? badgeTileColor(badge.art)
                                : AppColors.lineLight,
                            borderRadius: BorderRadius.circular(
                              unlocked ? 16 : 24,
                            ),
                          ),
                          child: Center(
                            child: unlocked
                                ? badgeSymbol(
                                    badge.art,
                                    size: 24,
                                    color: badgeSymbolColor(badge.art),
                                  )
                                : Icon(
                                    Icons.lock_outline,
                                    size: 20,
                                    color: muted,
                                  ),
                          ),
                        ),
                        if (unlocked)
                          const Positioned(
                            right: 0,
                            bottom: 0,
                            child: BadgeCheck(),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    badge.title,
                    textAlign: TextAlign.center,
                    style: AppText.inter(
                      13.5,
                      weight: FontWeight.w600,
                      color: unlocked ? AppColors.brownDeep : muted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    badge.subtitle,
                    textAlign: TextAlign.center,
                    style: AppText.inter(
                      11.5,
                      color: unlocked ? AppColors.mutedDeep : muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
