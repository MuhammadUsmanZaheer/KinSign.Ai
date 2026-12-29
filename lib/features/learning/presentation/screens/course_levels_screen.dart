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

/// "2:30".
String shortClock(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

void showLearningMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// 32 Course Levels: Beginner / Intermediate / Advanced tabs and the
/// lesson list of the chosen level.
class CourseLevelsScreen extends ConsumerStatefulWidget {
  const CourseLevelsScreen({super.key, required this.courseId});

  final String courseId;

  @override
  ConsumerState<CourseLevelsScreen> createState() => _CourseLevelsScreenState();
}

class _CourseLevelsScreenState extends ConsumerState<CourseLevelsScreen> {
  CourseLevel _level = CourseLevel.beginner;

  void _pickLevel(Course course, LearningProgress p, CourseLevel level) {
    if (!p.levelUnlocked(course, level)) {
      showLearningMessage(
        context,
        level == CourseLevel.intermediate
            ? 'Score 70% or more on the Beginner quiz to unlock Intermediate.'
            : 'Advanced is locked for now. It opens after Intermediate.',
      );
      return;
    }
    setState(() => _level = level);
  }

  void _openLesson(Course course, LearningProgress p, Lesson lesson) {
    if (p.isLocked(course, lesson)) {
      final next = p.nextLesson(course)!;
      showLearningMessage(
        context,
        'Locked. Finish lesson ${next.number} first.',
      );
      return;
    }
    context.push(AppRoutes.lessonPath(course.id, lesson.id));
  }

  void _openQuiz(Course course, LearningProgress p) {
    if (!p.quizUnlocked(course)) {
      showLearningMessage(
        context,
        'The level quiz unlocks after lesson ${course.lessons.length}.',
      );
      return;
    }
    context.push(AppRoutes.quizPath(course.id));
  }

  @override
  Widget build(BuildContext context) {
    final course = ref
        .watch(coursesProvider)
        .firstWhere((c) => c.id == widget.courseId);
    final p = ref.watch(learningProgressProvider);
    final next = p.nextLesson(course);
    final done = p.doneCount(course);

    final String buttonLabel;
    final VoidCallback buttonAction;
    if (next == null) {
      buttonLabel = 'TAKE LEVEL 1 QUIZ';
      buttonAction = () => _openQuiz(course, p);
    } else {
      buttonLabel = '${done == 0 ? 'START' : 'CONTINUE'} LESSON ${next.number}';
      buttonAction = () => _openLesson(course, p, next);
    }

    return KsScreen(
      bottom: Padding(
        padding: const EdgeInsets.fromLTRB(21, 10, 21, 24),
        child: ArrowButton(
          label: buttonLabel,
          onPressed: _level == CourseLevel.beginner ? buttonAction : null,
          color: AppColors.rust,
          height: 56,
          radius: 12,
          textStyle: AppText.outfit(
            17,
            weight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: 1,
          ),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(21, 24, 21, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Transform.translate(
            offset: const Offset(-8, 0),
            child: LearnTopBar(
              title: 'Course ${course.code}',
              style: AppText.outfit(
                17,
                weight: FontWeight.w600,
                color: AppColors.brownDeep,
              ),
              iconColor: AppColors.brownDeep,
              trailing: const BookmarkButton(color: AppColors.brownDeep),
            ),
          ),
          const SizedBox(height: 14),
          SpacedLabel(
            course.plainTitle.toUpperCase(),
            outfit: true,
            size: 12,
            spacing: 1.2,
          ),
          const SizedBox(height: 4),
          Semantics(
            header: true,
            child: Text(
              'Choose your level',
              style: AppText.outfit(
                28,
                weight: FontWeight.w700,
                color: AppColors.brownDeep,
              ),
            ),
          ),
          const SizedBox(height: 16),
          _LevelTabs(
            selected: _level,
            unlocked: (l) => p.levelUnlocked(course, l),
            onPick: (l) => _pickLevel(course, p, l),
          ),
          const SizedBox(height: 18),
          if (_level == CourseLevel.beginner) ...[
            _LevelCard(course: course, progress: p),
            const SizedBox(height: 23),
            Text(
              'Lessons',
              style: AppText.outfit(
                17,
                weight: FontWeight.w700,
                color: AppColors.brownDeep,
              ),
            ),
            const SizedBox(height: 12),
            for (final lesson in course.lessons) ...[
              _LessonRow(
                lesson: lesson,
                state: p.isDone(course, lesson)
                    ? _RowState.done
                    : (lesson.id == next?.id
                          ? _RowState.current
                          : _RowState.locked),
                subtitle: _subtitle(course, p, lesson, next),
                onTap: () => _openLesson(course, p, lesson),
              ),
              const SizedBox(height: 10),
            ],
            _QuizRow(
              course: course,
              unlocked: p.quizUnlocked(course),
              best: p.bestQuiz[course.id],
              onTap: () => _openQuiz(course, p),
            ),
          ] else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Text(
                '${_level.label} lessons for this course are coming soon.',
                textAlign: TextAlign.center,
                style: AppText.outfit(15, color: AppColors.mutedOutfit),
              ),
            ),
        ],
      ),
    );
  }

  String _subtitle(Course c, LearningProgress p, Lesson l, Lesson? next) {
    final time = shortClock(l.durationSeconds);
    if (p.isDone(c, l)) {
      final score = p.scoreOf(c, l);
      return score == null ? '$time · Done' : '$time · Score $score%';
    }
    if (l.id == next?.id) {
      final watched = p.positions[l.id] ?? 0;
      return watched > 0
          ? 'In progress · ${shortClock(l.durationSeconds - watched)} left'
          : 'Up next · $time';
    }
    return time;
  }
}

class _LevelTabs extends StatelessWidget {
  const _LevelTabs({
    required this.selected,
    required this.unlocked,
    required this.onPick,
  });

  final CourseLevel selected;
  final bool Function(CourseLevel) unlocked;
  final ValueChanged<CourseLevel> onPick;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.noticeBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (final level in CourseLevel.values)
            Expanded(
              child: Semantics(
                button: true,
                selected: level == selected,
                label: unlocked(level) ? level.label : '${level.label}, locked',
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onPick(level),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    alignment: Alignment.center,
                    decoration: level == selected
                        ? BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(11),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x14000000),
                                blurRadius: 6,
                                offset: Offset(0, 2),
                              ),
                            ],
                          )
                        : null,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!unlocked(level)) ...[
                            const Icon(
                              Icons.lock_outline,
                              size: 13,
                              color: AppColors.mutedOutfit,
                            ),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            level.label,
                            style: AppText.outfit(
                              14,
                              weight: FontWeight.w600,
                              color: level == selected
                                  ? AppColors.rust
                                  : AppColors.mutedOutfit,
                            ),
                          ),
                        ],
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

class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.course, required this.progress});

  final Course course;
  final LearningProgress progress;

  @override
  Widget build(BuildContext context) {
    final p = progress;
    final passed = p.levelUnlocked(course, CourseLevel.intermediate);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.iconCameraBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Beginner · Level 1',
                  style: AppText.outfit(
                    16,
                    weight: FontWeight.w700,
                    color: AppColors.brownDeep,
                  ),
                ),
              ),
              Text(
                '${p.doneCount(course)} of ${course.lessons.length} done',
                style: AppText.outfit(
                  13,
                  weight: FontWeight.w700,
                  color: AppColors.rust,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Semantics(
            label: '${p.percent(course)} percent of Level 1 done',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: LinearProgressIndicator(
                value: p.ratio(course),
                minHeight: 9,
                color: AppColors.rust,
                backgroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            passed
                ? 'Level quiz passed. Intermediate is unlocked!'
                : 'Finish the level quiz with 70%+ to unlock Intermediate.',
            style: AppText.outfit(12, color: AppColors.mutedOutfit),
          ),
        ],
      ),
    );
  }
}

enum _RowState { done, current, locked }

class _LessonRow extends StatelessWidget {
  const _LessonRow({
    required this.lesson,
    required this.state,
    required this.subtitle,
    required this.onTap,
  });

  final Lesson lesson;
  final _RowState state;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locked = state == _RowState.locked;
    final (Color circle, IconData icon, Color iconColor) = switch (state) {
      _RowState.done => (AppColors.success, Icons.check, Colors.white),
      _RowState.current => (
        AppColors.terracotta,
        Icons.play_arrow,
        AppColors.brownDeep,
      ),
      _RowState.locked => (
        AppColors.toggleOff,
        Icons.lock_outline,
        AppColors.mutedOutfit,
      ),
    };
    final status = switch (state) {
      _RowState.done => 'done',
      _RowState.current => 'up next',
      _RowState.locked => 'locked',
    };
    return _RowShell(
      semanticLabel:
          'Lesson ${lesson.number}, ${lesson.title}, $subtitle, $status',
      background: locked ? AppColors.noticeBg : Colors.white,
      border: switch (state) {
        _RowState.current => const BorderSide(
          color: AppColors.terracotta,
          width: 1.5,
        ),
        _RowState.done => const BorderSide(color: AppColors.cardBorder),
        _RowState.locked => BorderSide.none,
      },
      leading: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(color: circle, shape: BoxShape.circle),
        child: Icon(icon, size: locked ? 15 : 18, color: iconColor),
      ),
      title: '${lesson.number} · ${lesson.title}',
      subtitle: subtitle,
      muted: locked,
      onTap: onTap,
    );
  }
}

class _QuizRow extends StatelessWidget {
  const _QuizRow({
    required this.course,
    required this.unlocked,
    required this.best,
    required this.onTap,
  });

  final Course course;
  final bool unlocked;
  final double? best;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final best = this.best;
    final subtitle = !unlocked
        ? 'Unlocks after lesson ${course.lessons.length}'
        : (best == null
              ? 'Ready when you are'
              : 'Best score ${(best * 100).round()}%');
    return _RowShell(
      semanticLabel:
          'Level 1 Quiz, ${course.quiz.length} questions, $subtitle${unlocked ? '' : ', locked'}',
      background: unlocked ? Colors.white : AppColors.noticeBg,
      border: unlocked
          ? const BorderSide(color: AppColors.cardBorder)
          : BorderSide.none,
      leading: Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          color: AppColors.toggleOff,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.assignment_turned_in_outlined,
          size: 16,
          color: AppColors.mutedOutfit,
        ),
      ),
      title: 'Level 1 Quiz · ${course.quiz.length} questions',
      subtitle: subtitle,
      muted: !unlocked,
      onTap: onTap,
    );
  }
}

class _RowShell extends StatelessWidget {
  const _RowShell({
    required this.semanticLabel,
    required this.background,
    required this.border,
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.muted,
    required this.onTap,
  });

  final String semanticLabel;
  final Color background;
  final BorderSide border;
  final Widget leading;
  final String title;
  final String subtitle;
  final bool muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: border,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
              child: Row(
                children: [
                  leading,
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppText.outfit(
                            15,
                            weight: FontWeight.w600,
                            color: muted
                                ? AppColors.mutedOutfit
                                : AppColors.brownDeep,
                          ),
                        ),
                        Text(
                          subtitle,
                          style: AppText.outfit(
                            11,
                            color: AppColors.mutedOutfit,
                          ),
                        ),
                      ],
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
