import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/ks_screen.dart';
import '../../domain/learning_models.dart';
import '../providers/learning_providers.dart';
import '../widgets/learning_widgets.dart';
import 'course_levels_screen.dart' show showLearningMessage;
import 'practice_result_screen.dart' show PracticeExit;

/// "02:30".
String videoClock(int seconds) =>
    '${(seconds ~/ 60).toString().padLeft(2, '0')}:'
    '${(seconds % 60).toString().padLeft(2, '0')}';

/// Marks [lesson] done and opens the next lesson, or the level quiz after
/// the last one. Used by Lesson (16) and AI Practice Result (33).
void goToNextLesson(
  BuildContext context,
  WidgetRef ref,
  Course course,
  Lesson lesson,
) {
  ref.read(learningProgressProvider.notifier).completeLesson(course, lesson);
  final i = course.indexOf(lesson);
  if (i + 1 < course.lessons.length) {
    context.pushReplacement(
      AppRoutes.lessonPath(course.id, course.lessons[i + 1].id),
    );
  } else {
    context.pushReplacement(AppRoutes.quizPath(course.id));
  }
}

/// 16 Lesson: the lesson video, the instructor's tip, AI practice and
/// Next Lesson.
class LessonScreen extends ConsumerStatefulWidget {
  const LessonScreen({
    super.key,
    required this.courseId,
    required this.lessonId,
  });

  final String courseId;
  final String lessonId;

  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  late final Course _course = ref
      .read(coursesProvider)
      .firstWhere((c) => c.id == widget.courseId);
  late final Lesson _lesson = _course.lessonById(widget.lessonId)!;
  late int _position =
      ref.read(learningProgressProvider).positions[_lesson.id] ?? 0;
  Timer? _ticker;
  bool _muted = false;

  bool get _playing => _ticker != null;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  // TODO(lessons): play the real PSL lesson clip here with the
  // video_player package (assets/lessons/ or Firebase Storage).
  void _togglePlay() {
    if (_playing) {
      _pause();
      return;
    }
    if (_position >= _lesson.durationSeconds) _position = 0;
    setState(() {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    });
  }

  void _tick() {
    if (!mounted) return;
    setState(() => _position++);
    if (_position >= _lesson.durationSeconds) {
      _position = _lesson.durationSeconds;
      _pause();
    } else if (_position % 5 == 0) {
      _save();
    }
  }

  void _pause() {
    _ticker?.cancel();
    if (mounted) setState(() => _ticker = null);
    _save();
  }

  void _save() => ref
      .read(learningProgressProvider.notifier)
      .savePosition(_lesson, _position);

  void _seek(double seconds) {
    setState(() => _position = seconds.round());
    _save();
  }

  Future<void> _record() async {
    if (_playing) _pause();
    final exit = await context.push<PracticeExit>(
      AppRoutes.practicePath(_course.id, _lesson.id),
    );
    // "Try Again" (or Back) returns here to practise again.
    if (mounted && exit == PracticeExit.nextLesson) _next();
  }

  void _next() {
    if (_playing) _pause();
    goToNextLesson(context, ref, _course, _lesson);
  }

  @override
  Widget build(BuildContext context) {
    final lesson = _lesson;
    return KsScreen(
      padding: const EdgeInsets.fromLTRB(31, 20, 31, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Transform.translate(
            offset: const Offset(-12, 0),
            child: LearnTopBar(
              title: 'PSL ${_course.topic} - Lesson ${lesson.number}',
              style: AppText.inter(
                18.5,
                weight: FontWeight.w600,
                color: AppColors.brownInter,
              ),
              trailing: const BookmarkButton(),
            ),
          ),
          const SizedBox(height: 32),
          SpacedLabel(_course.plainTitle.toUpperCase(), size: 11, spacing: 2.2),
          const SizedBox(height: 6),
          Semantics(
            header: true,
            child: Text(
              lesson.heading,
              style: AppText.inter(
                27,
                weight: FontWeight.w700,
                color: AppColors.brownInter,
                letterSpacing: -0.3,
              ),
            ),
          ),
          const SizedBox(height: 16),
          _VideoPlaceholder(
            chip: lesson.chip,
            position: _position,
            duration: lesson.durationSeconds,
            playing: _playing,
            muted: _muted,
            onPlay: _togglePlay,
            onSeek: _seek,
            onMute: () => setState(() => _muted = !_muted),
            onFullScreen: () => showLearningMessage(
              context,
              'Full screen comes with the real lesson videos.',
            ),
          ),
          const SizedBox(height: 29),
          Container(
            constraints: const BoxConstraints(minHeight: 163),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            decoration: BoxDecoration(
              color: AppColors.fieldFill,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.editBg,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: const Icon(
                        Icons.lightbulb_outline,
                        size: 17,
                        color: AppColors.rust,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Instructor:',
                      style: AppText.inter(
                        15,
                        weight: FontWeight.w600,
                        color: AppColors.rust,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: lesson.tipLead,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      TextSpan(text: lesson.tipRest),
                    ],
                  ),
                  style: AppText.inter(
                    15.5,
                    color: AppColors.brownInter,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 29),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 183,
                  child: _LessonButton(
                    onTap: _record,
                    color: AppColors.cameraBg,
                    border: const BorderSide(color: AppColors.outlineBorder),
                    children: [
                      const Icon(
                        Icons.photo_camera_outlined,
                        size: 20,
                        color: AppColors.mutedInter,
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        fit: FlexFit.loose,
                        child: Text(
                          'Record & Check (AI)',
                          style: AppText.inter(
                            13.5,
                            weight: FontWeight.w600,
                            color: AppColors.brownInter,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  flex: 150,
                  child: _LessonButton(
                    onTap: _next,
                    color: AppColors.apricot,
                    children: [
                      Flexible(
                        child: Text(
                          'Next Lesson',
                          style: AppText.inter(
                            14.5,
                            weight: FontWeight.w500,
                            color: AppColors.brownInter,
                          ),
                        ),
                      ),
                      const SizedBox(width: 18),
                      const Icon(
                        Icons.arrow_forward,
                        size: 20,
                        color: AppColors.brownInter,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          const Spacer(),
          Text(
            'Watch. Practice. Make it yours.',
            textAlign: TextAlign.center,
            style: AppText.inter(12, color: AppColors.mutedInter),
          ),
        ],
      ),
    );
  }
}

class _LessonButton extends StatelessWidget {
  const _LessonButton({
    required this.onTap,
    required this.color,
    required this.children,
    this.border = BorderSide.none,
  });

  final VoidCallback onTap;
  final Color color;
  final BorderSide border;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: border,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 57),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            // Shrinks the label instead of wrapping on narrow phones.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(mainAxisSize: MainAxisSize.min, children: children),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dark lesson player. A placeholder until the real clips exist.
class _VideoPlaceholder extends StatelessWidget {
  const _VideoPlaceholder({
    required this.chip,
    required this.position,
    required this.duration,
    required this.playing,
    required this.muted,
    required this.onPlay,
    required this.onSeek,
    required this.onMute,
    required this.onFullScreen,
  });

  final String chip;
  final int position;
  final int duration;
  final bool playing;
  final bool muted;
  final VoidCallback onPlay;
  final ValueChanged<double> onSeek;
  final VoidCallback onMute;
  final VoidCallback onFullScreen;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(17, 17, 17, 8),
      decoration: BoxDecoration(
        color: AppColors.videoBg,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.videoChip,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    chip,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.inter(
                      10,
                      weight: FontWeight.w700,
                      color: AppColors.masteryBg,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Spacer(),
              Text(
                'PSL LEVEL 1',
                style: AppText.inter(
                  10,
                  weight: FontWeight.w500,
                  color: AppColors.fieldBorder,
                ),
              ),
              const SizedBox(width: 20),
            ],
          ),
          const SizedBox(height: 22),
          Semantics(
            button: true,
            label: playing ? 'Pause lesson' : 'Play lesson',
            excludeSemantics: true,
            child: GestureDetector(
              onTap: onPlay,
              child: Container(
                width: 62,
                height: 62,
                decoration: const BoxDecoration(
                  color: AppColors.apricot,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  playing ? Icons.pause : Icons.play_arrow,
                  size: 34,
                  color: AppColors.videoBg,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            playing ? 'Playing…' : 'Play lesson',
            style: AppText.inter(
              12,
              weight: FontWeight.w500,
              color: AppColors.cream,
            ),
          ),
          const SizedBox(height: 14),
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 5,
              activeTrackColor: AppColors.apricot,
              inactiveTrackColor: AppColors.videoTrack,
              thumbColor: AppColors.courseAlphabet,
              overlayShape: SliderComponentShape.noOverlay,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
              trackShape: const RoundedRectSliderTrackShape(),
            ),
            child: Semantics(
              label: 'Lesson position',
              child: Slider(
                value: position.clamp(0, duration).toDouble(),
                max: duration.toDouble(),
                onChanged: onSeek,
              ),
            ),
          ),
          Row(
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: videoClock(position),
                      style: const TextStyle(color: Colors.white),
                    ),
                    TextSpan(text: '  / ${videoClock(duration)}'),
                  ],
                ),
                style: AppText.inter(10.5, color: AppColors.fieldBorder),
              ),
              const Spacer(),
              IconButton(
                tooltip: muted ? 'Sound on' : 'Mute',
                onPressed: onMute,
                icon: Icon(
                  muted ? Icons.volume_off_outlined : Icons.volume_up_outlined,
                  size: 20,
                  color: AppColors.cream,
                ),
              ),
              IconButton(
                tooltip: 'Full screen',
                onPressed: onFullScreen,
                icon: const Icon(
                  Icons.fullscreen,
                  size: 24,
                  color: AppColors.cream,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
