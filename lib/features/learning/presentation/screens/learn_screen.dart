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

/// The course to suggest: the first started-but-unfinished course, else
/// the first unfinished one.
Course currentCourse(List<Course> courses, LearningProgress p) =>
    courses
        .where((c) => p.doneCount(c) > 0 && p.nextLesson(c) != null)
        .firstOrNull ??
    courses.where((c) => p.nextLesson(c) != null).firstOrNull ??
    courses.first;

/// 14 E-Learning Modules: the Learn tab.
class LearnScreen extends ConsumerStatefulWidget {
  const LearnScreen({super.key});

  @override
  ConsumerState<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends ConsumerState<LearnScreen> {
  PageController? _pages;
  double _viewport = 0;
  int _page = 0;

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  /// Cards are 281 wide with the next card peeking in, as in the design.
  PageController _controllerFor(double width) {
    final fraction = ((281 + 15) / width).clamp(0.5, 1.0);
    if (_pages == null || _viewport != fraction) {
      _pages?.dispose();
      _viewport = fraction;
      _pages = PageController(viewportFraction: fraction, initialPage: _page);
    }
    return _pages!;
  }

  @override
  Widget build(BuildContext context) {
    final courses = ref.watch(coursesProvider);
    final progress = ref.watch(learningProgressProvider);
    final current = currentCourse(courses, progress);
    final width = MediaQuery.sizeOf(context).width;
    final pages = _controllerFor(width - 25);

    return KsScreen(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(25, 20, 25, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: SpacedLabel('KINSIGN AI', size: 12),
                  ),
                ),
                Material(
                  color: AppColors.iconTile,
                  borderRadius: BorderRadius.circular(16),
                  child: IconButton(
                    tooltip: 'My progress',
                    constraints: const BoxConstraints.tightFor(
                      width: 50,
                      height: 50,
                    ),
                    onPressed: () => context.push(AppRoutes.learningProgress),
                    icon: const Icon(
                      Icons.menu_book_outlined,
                      color: AppColors.brownInter,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(25, 0, 25, 0),
            child: Semantics(
              header: true,
              child: Text(
                'E-Learning Modules',
                style: AppText.inter(
                  28,
                  weight: FontWeight.w700,
                  color: AppColors.brownInter,
                  letterSpacing: -0.3,
                ),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Text(
              'Choose a course to start practicing!',
              style: AppText.inter(15.5, color: AppColors.mutedInter),
            ),
          ),
          const SizedBox(height: 36),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Text(
              'Beginner Courses (PSL Level 1)',
              style: AppText.inter(
                18,
                weight: FontWeight.w700,
                color: AppColors.brownInter,
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 306,
            child: PageView.builder(
              controller: pages,
              padEnds: false,
              itemCount: courses.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, i) => Padding(
                padding: EdgeInsets.only(left: i == 0 ? 25 : 0, right: 15),
                child: _CourseCard(
                  course: courses[i],
                  index: i,
                  progress: progress,
                  featured: courses[i].id == current.id,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _Dots(count: courses.length, active: _page),
          const SizedBox(height: 42),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Text(
              'Practice & Review',
              style: AppText.inter(
                20,
                weight: FontWeight.w700,
                color: AppColors.brownInter,
              ),
            ),
          ),
          const SizedBox(height: 20),
          _PracticeTile(
            icon: Icons.assignment_turned_in_outlined,
            iconBg: AppColors.iconHelpBg,
            iconColor: AppColors.masteryBar,
            title: 'PSL Vocabulary Quiz',
            subtitle: 'Put your sign knowledge to the test.',
            onTap: () => context.push(AppRoutes.quizPath(current.id)),
          ),
          const SizedBox(height: 10),
          _PracticeTile(
            icon: Icons.back_hand_outlined,
            iconBg: AppColors.editBg,
            iconColor: AppColors.rust,
            title: 'Sign Practice',
            subtitle: 'Build confidence, one sign at a time.',
            onTap: () {
              final lesson =
                  progress.nextLesson(current) ?? current.lessons.first;
              context.push(AppRoutes.lessonPath(current.id, lesson.id));
            },
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({
    required this.course,
    required this.index,
    required this.progress,
    required this.featured,
  });

  final Course course;
  final int index;
  final LearningProgress progress;

  /// The suggested course gets the filled button; others a text link.
  final bool featured;

  @override
  Widget build(BuildContext context) {
    final percent = progress.percent(course);
    final label = percent == 0
        ? 'START'
        : (percent == 100 ? 'REVIEW' : 'CONTINUE');
    void open() => context.push(AppRoutes.coursePath(course.id));
    final meta =
        '${course.lessons.length} lessons · ${course.minutes} min'
        '${percent > 0 ? ' · $percent% done' : ''}';

    return Material(
      color: courseColor(index),
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(21, 15, 21, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: SpacedLabel(
                      'COURSE ${course.code}',
                      size: 11,
                      color: AppColors.mutedInter,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.creamWelcome,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Text(
                      'PSL 1',
                      style: AppText.inter(
                        10,
                        weight: FontWeight.w700,
                        color: AppColors.rust,
                      ),
                    ),
                  ),
                ],
              ),
              const Expanded(child: SizedBox()),
              Padding(
                padding: const EdgeInsets.only(left: 56),
                child: CourseArt(index: index),
              ),
              const Expanded(child: SizedBox()),
              Text(
                course.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.inter(
                  22,
                  weight: FontWeight.w700,
                  color: AppColors.brownInter,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                meta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.inter(13, color: AppColors.mutedInter),
              ),
              const SizedBox(height: 18),
              if (featured)
                ArrowButton(
                  label: label,
                  onPressed: open,
                  color: AppColors.rust,
                  textStyle: AppText.inter(
                    12.5,
                    weight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.6,
                  ),
                )
              else
                SizedBox(
                  height: 40,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      percent == 0 ? 'Explore course →' : '$label →',
                      style: AppText.inter(
                        14,
                        weight: FontWeight.w600,
                        color: AppColors.brownInter,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.active});

  final int count;
  final int active;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Course ${active + 1} of $count',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: i == active ? 25 : 6.5,
              height: 6.5,
              decoration: BoxDecoration(
                color: i == active ? AppColors.rust : AppColors.fieldBorder,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
    );
  }
}

class _PracticeTile extends StatelessWidget {
  const _PracticeTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: Material(
        color: AppColors.fieldFill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.cardBorder, width: 1.2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 77),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 16, 10),
              child: Row(
                children: [
                  Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: iconColor, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppText.inter(
                            16,
                            weight: FontWeight.w600,
                            color: AppColors.brownInter,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: AppText.inter(
                            11.5,
                            color: AppColors.mutedInter,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.mutedInter),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
