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

/// 20 Quiz: one question at a time with four options. The answer shows
/// right/wrong colours as soon as it is picked.
class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key, required this.courseId});

  final String courseId;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  late final Course _course = ref
      .read(coursesProvider)
      .firstWhere((c) => c.id == widget.courseId);
  final List<int> _chosen = [];
  int _index = 0;

  int? get _picked => _chosen.length > _index ? _chosen[_index] : null;
  bool get _isLast => _index == _course.quiz.length - 1;

  void _pick(int option) {
    if (_picked != null) return; // One answer per question.
    setState(() => _chosen.add(option));
  }

  void _next() {
    if (!_isLast) {
      setState(() => _index++);
      return;
    }
    final result = ref
        .read(learningProgressProvider.notifier)
        .finishQuiz(_course, _chosen);
    context.pushReplacement(
      AppRoutes.quizResultPath(_course.id),
      extra: result,
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = _course.quiz[_index];
    final picked = _picked;
    return KsScreen(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The design has no skip link; keep the brand where it is there.
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: TranslateHeader(section: 'PSL QUIZ', sectionIndent: 27),
          ),
          const SizedBox(height: 40),
          const Spacer(),
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              'Question ${_index + 1} of ${_course.quiz.length}',
              textAlign: TextAlign.center,
              style: AppText.nunito(
                26,
                weight: FontWeight.w700,
                color: AppColors.brown,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'What does this sign mean?',
            textAlign: TextAlign.center,
            style: AppText.robotoMono(13.5),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: QuizSignPicture(question: q),
          ),
          const SizedBox(height: 28),
          for (var i = 0; i < q.options.length; i++) ...[
            _Option(
              label:
                  '${String.fromCharCode(65 + i)}) ${q.options[i].toUpperCase()}',
              state: picked == null
                  ? _OptionState.idle
                  : i == q.correctIndex
                  ? _OptionState.correct
                  : (i == picked ? _OptionState.wrong : _OptionState.idle),
              onTap: picked == null ? () => _pick(i) : null,
            ),
            const SizedBox(height: 7),
          ],
          const SizedBox(height: 24),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 34),
            child: KsButton(
              label: _isLast ? 'FINISH QUIZ' : 'NEXT QUESTION',
              onPressed: picked == null ? null : _next,
              color: AppColors.peach,
              height: 60,
              textStyle: AppText.nunito(
                17.5,
                weight: FontWeight.w800,
                color: AppColors.brown,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _OptionState { idle, correct, wrong }

class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.state,
    required this.onTap,
  });

  final String label;
  final _OptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (Color bg, IconData? icon, String said) = switch (state) {
      _OptionState.idle => (AppColors.quizOption, null, ''),
      _OptionState.correct => (
        AppColors.success,
        Icons.check_circle_outline,
        ', correct',
      ),
      _OptionState.wrong => (
        AppColors.roleDeaf,
        Icons.cancel_outlined,
        ', wrong',
      ),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 27),
      child: Semantics(
        button: true,
        label: '$label$said',
        excludeSemantics: true,
        child: Material(
          color: bg,
          borderRadius: BorderRadius.circular(30),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 60),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 22, color: AppColors.brown),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: AppText.nunito(
                          17.5,
                          weight: FontWeight.w800,
                          color: AppColors.brown,
                        ),
                      ),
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
