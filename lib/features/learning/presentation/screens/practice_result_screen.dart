import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/ks_screen.dart';
import '../../../translate/domain/sign_prediction.dart';
import '../../domain/learning_models.dart';
import '../providers/learning_providers.dart';
import '../widgets/learning_widgets.dart';
import 'course_levels_screen.dart' show showLearningMessage;

/// What 33 tells Lesson (16) when it closes.
enum PracticeExit { tryAgain, nextLesson }

/// 33 AI Practice Result: records the sign, asks the recogniser what it
/// saw and compares it with the lesson's sign. 80%+ counts as correct.
class PracticeResultScreen extends ConsumerStatefulWidget {
  const PracticeResultScreen({
    super.key,
    required this.courseId,
    required this.lessonId,
  });

  final String courseId;
  final String lessonId;

  @override
  ConsumerState<PracticeResultScreen> createState() =>
      _PracticeResultScreenState();
}

class _PracticeResultScreenState extends ConsumerState<PracticeResultScreen> {
  late final Course _course = ref
      .read(coursesProvider)
      .firstWhere((c) => c.id == widget.courseId);
  late final Lesson _lesson = _course.lessonById(widget.lessonId)!;
  StreamSubscription<SignPrediction>? _sub;

  /// Score from 0 to 1, once the check is done.
  double? _score;

  @override
  void initState() {
    super.initState();
    _sub = ref
        .read(practiceRecognizerProvider(_lesson.sign))
        .start()
        .listen(_onPrediction);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _onPrediction(SignPrediction p) {
    _sub?.cancel();
    _sub = null;
    // A different sign than the lesson's counts as a low score.
    final same = p.word.toUpperCase() == _lesson.sign.toUpperCase();
    final score = same ? p.confidence : p.confidence * 0.4;
    ref
        .read(learningProgressProvider.notifier)
        .recordPractice(_lesson, (score * 100).round());
    setState(() => _score = score);
  }

  String get _title {
    final t = _lesson.title;
    return t.startsWith('Letter') || t.startsWith('Number')
        ? 'Your ${t[0].toLowerCase()}${t.substring(1)}'
        : 'Your sign "$t"';
  }

  @override
  Widget build(BuildContext context) {
    final score = _score;
    final correct = score != null && score >= practicePassMark;
    return KsScreen(
      bottom: Padding(
        padding: const EdgeInsets.fromLTRB(21, 10, 20, 28),
        child: Row(
          children: [
            Expanded(
              child: _BottomButton(
                label: 'Try Again',
                icon: Icons.refresh,
                iconFirst: true,
                color: AppColors.toggleOff,
                border: const BorderSide(color: AppColors.fieldBorder),
                onTap: () => context.pop(PracticeExit.tryAgain),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: _BottomButton(
                label: 'Next Lesson',
                icon: Icons.arrow_forward,
                color: AppColors.peach,
                onTap: () => context.pop(PracticeExit.nextLesson),
              ),
            ),
          ],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(21, 24, 21, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Transform.translate(
            offset: const Offset(-8, 0),
            child: LearnTopBar(
              title: '${_course.topic} - Lesson ${_lesson.number}',
              style: AppText.outfit(
                17,
                weight: FontWeight.w600,
                color: AppColors.brownDeep,
              ),
              iconColor: AppColors.brownDeep,
            ),
          ),
          const SizedBox(height: 14),
          const SpacedLabel(
            'AI SIGN CHECK',
            outfit: true,
            size: 12,
            spacing: 1.2,
          ),
          const SizedBox(height: 2),
          Semantics(
            header: true,
            child: Text(
              _title,
              style: AppText.outfit(
                27,
                weight: FontWeight.w700,
                color: AppColors.brownDeep,
              ),
            ),
          ),
          const SizedBox(height: 20),
          _RecordingCard(
            checking: score == null,
            correct: correct,
            onReplay: () => showLearningMessage(
              context,
              'Replay comes with the camera recording.',
            ),
          ),
          const SizedBox(height: 18),
          if (score == null)
            _CheckingCard()
          else
            _ResultCard(lesson: _lesson, score: score, correct: correct),
        ],
      ),
    );
  }
}

class _RecordingCard extends StatelessWidget {
  const _RecordingCard({
    required this.checking,
    required this.correct,
    required this.onReplay,
  });

  final bool checking;
  final bool correct;
  final VoidCallback onReplay;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 205,
      decoration: BoxDecoration(
        color: AppColors.videoBg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: CustomPaint(
                painter: _PracticeHandPainter(showThumb: !checking && !correct),
              ),
            ),
          ),
          Positioned(
            left: 16,
            top: 15,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.videoChip,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                checking ? 'RECORDING…' : 'YOUR RECORDING',
                style: AppText.outfit(
                  11,
                  weight: FontWeight.w700,
                  color: AppColors.cream,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
          Positioned(
            right: 14,
            bottom: 14,
            child: Material(
              color: AppColors.peach,
              shape: const CircleBorder(),
              child: IconButton(
                tooltip: 'Replay recording',
                onPressed: checking ? null : onReplay,
                constraints: const BoxConstraints.tightFor(
                  width: 45,
                  height: 45,
                ),
                icon: const Icon(
                  Icons.play_arrow,
                  size: 22,
                  color: AppColors.brownDeep,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PracticeHandPainter extends CustomPainter {
  _PracticeHandPainter({required this.showThumb});

  /// Circles the thumb in yellow (the part to fix).
  final bool showThumb;

  @override
  void paint(Canvas canvas, Size size) {
    final o = Offset(size.width / 2 - 20, 30);
    Offset p(double x, double y) => o + Offset(x, y);
    final wrist = p(20, 145);
    final palm = p(10, 75);
    final thumbBase = p(-6, 98);
    final thumbTip = p(-14, 56);
    final tips = [p(2, 22), p(16, 10), p(32, 12), p(46, 28)];
    final bone = Paint()
      ..color = AppColors.apricot
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(wrist, palm, bone);
    canvas.drawLine(wrist, thumbBase, bone);
    canvas.drawLine(thumbBase, thumbTip, bone);
    for (final t in tips) {
      canvas.drawLine(palm, t, bone);
    }
    final dot = Paint()..color = AppColors.apricot;
    for (final pt in [wrist, palm, thumbBase, ...tips]) {
      canvas.drawCircle(pt, 4.5, dot);
    }
    if (showThumb) {
      canvas.drawCircle(
        thumbTip,
        4.5,
        Paint()..color = const Color(0xFFF2C94C),
      );
      canvas.drawCircle(
        thumbTip,
        10,
        Paint()
          ..color = const Color(0xFFF2C94C)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
    } else {
      canvas.drawCircle(thumbTip, 4.5, dot);
    }
  }

  @override
  bool shouldRepaint(_PracticeHandPainter old) => old.showThumb != showThumb;
}

class _CheckingCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration,
      child: Row(
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: AppColors.terracotta,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                'Checking your sign…',
                style: AppText.outfit(
                  17,
                  weight: FontWeight.w600,
                  color: AppColors.brownDeep,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final _cardDecoration = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(16),
  border: Border.all(color: AppColors.cardBorder),
);

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.lesson,
    required this.score,
    required this.correct,
  });

  final Lesson lesson;
  final double score;
  final bool correct;

  @override
  Widget build(BuildContext context) {
    final percent = (score * 100).round();
    final heading = correct
        ? 'Great signing!'
        : (score >= 0.6 ? 'Almost there!' : 'Keep practising');
    return Container(
      padding: const EdgeInsets.fromLTRB(19, 19, 19, 19),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            liveRegion: true,
            label: '$percent percent. $heading',
            child: Row(
              children: [
                ProgressRing(
                  value: score,
                  size: 77,
                  stroke: 8,
                  color: correct ? AppColors.success : AppColors.terracotta,
                  child: Text(
                    '$percent%',
                    style: AppText.outfit(
                      18,
                      weight: FontWeight.w700,
                      color: AppColors.brownDeep,
                    ),
                  ),
                ),
                const SizedBox(width: 17),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        heading,
                        style: AppText.outfit(
                          20,
                          weight: FontWeight.w700,
                          color: AppColors.brownDeep,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '80% or more counts as correct.',
                        style: AppText.outfit(
                          12.5,
                          color: AppColors.mutedOutfit,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          for (final check in lesson.checks)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  const Icon(Icons.check, size: 18, color: AppColors.liveDot),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      check,
                      style: AppText.outfit(14, color: AppColors.brownDeep),
                    ),
                  ),
                ],
              ),
            ),
          if (!correct) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: BoxDecoration(
                color: AppColors.warnBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 18,
                    color: AppColors.warnText,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${lesson.fixLabel} ',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(text: lesson.fixText),
                        ],
                      ),
                      style: AppText.outfit(
                        13,
                        color: AppColors.brownDeep,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BottomButton extends StatelessWidget {
  const _BottomButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.iconFirst = false,
    this.border = BorderSide.none,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool iconFirst;
  final BorderSide border;

  @override
  Widget build(BuildContext context) {
    final iconW = Icon(icon, size: 18, color: AppColors.brownDeep);
    final text = Flexible(
      child: Text(
        label,
        style: AppText.outfit(
          15,
          weight: FontWeight.w600,
          color: AppColors.brownDeep,
        ),
      ),
    );
    return Material(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: border,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 54),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: iconFirst
                ? [iconW, const SizedBox(width: 8), text]
                : [text, const SizedBox(width: 8), iconW],
          ),
        ),
      ),
    );
  }
}
