import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../../data/progress_report.dart';
import '../../domain/learning_summary.dart';
import '../providers/profile_providers.dart';
import '../widgets/profile_widgets.dart';

/// 10 Learning Progress & History: study time, completed lessons, average
/// accuracy and recent lessons, all from the Flow 3 learning data.
/// "Export Progress Report" makes a PDF and opens the share sheet.
class LearningHistoryScreen extends ConsumerStatefulWidget {
  const LearningHistoryScreen({super.key});

  @override
  ConsumerState<LearningHistoryScreen> createState() =>
      _LearningHistoryScreenState();
}

class _LearningHistoryScreenState extends ConsumerState<LearningHistoryScreen> {
  bool _exporting = false;

  Future<void> _export(LearningSummary summary) async {
    final user = ref.read(sessionProvider);
    if (user == null || _exporting) return;
    setState(() => _exporting = true);
    try {
      final bytes = await buildProgressReport(
        name: user.name,
        role: user.role.label,
        summary: summary,
        now: ref.read(clockProvider)(),
      );
      await ref.read(pdfSharerProvider)(bytes, 'kinsign-progress-report.pdf');
    } on Exception {
      if (mounted) showProfileMessage(context, 'Could not create the report.');
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(learningSummaryProvider);
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Column(
          children: [
            const BackTitle(title: 'Learning Progress & History'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(21, 22, 21, 24),
                children: [
                  _StudyTimeCard(label: s.studyTimeLabel),
                  const SizedBox(height: 13),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _StatCard(
                            label: 'Completed Lessons',
                            value: '${s.lessonsDone}/${s.lessonsTotal}',
                            ratio: s.lessonsRatio,
                            color: AppColors.terracotta,
                          ),
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: _StatCard(
                            label: 'Average Accuracy',
                            value: s.accuracy == null ? '–' : '${s.accuracy}%',
                            ratio: (s.accuracy ?? 0) / 100,
                            color: AppColors.masteryBar,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  const SectionHeading(
                    title: 'Recent Learning History',
                    subtitle: 'Your latest completed PSL lessons',
                  ),
                  const SizedBox(height: 14),
                  if (s.history.isEmpty)
                    Text(
                      'No lessons completed yet. Finish a lesson in Learn to '
                      'see it here.',
                      style: pInter(12.5, color: AppColors.mutedInter),
                    ),
                  for (final r in s.history)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 13),
                      child: _HistoryCard(record: r),
                    ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 53,
                    child: FilledButton.icon(
                      onPressed: _exporting ? null : () => _export(s),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.terracotta,
                        foregroundColor: AppColors.brownDeep,
                        disabledBackgroundColor: AppColors.badgeBg,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      icon: _exporting
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.download_outlined, size: 21),
                      label: Text(
                        'Export Progress Report',
                        style: pInter(15.5, weight: FontWeight.w500),
                      ),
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

class _StudyTimeCard extends StatelessWidget {
  const _StudyTimeCard({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Total Study Time: $label',
      excludeSemantics: true,
      child: ProfileCard(
        color: AppColors.avatarBg,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        child: Row(
          children: [
            const IconTile(
              icon: Icons.schedule,
              size: 44,
              background: AppColors.editBg,
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Study Time',
                    style: pInter(12.5, color: AppColors.mutedInter),
                  ),
                  const SizedBox(height: 2),
                  Text(label, style: pInter(26, weight: FontWeight.w700)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.ratio,
    required this.color,
  });

  final String label;
  final String value;
  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '$label: $value',
      excludeSemantics: true,
      child: ProfileCard(
        padding: const EdgeInsets.fromLTRB(15, 16, 15, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: pInter(12, color: AppColors.mutedInter)),
            const SizedBox(height: 10),
            Text(value, style: pInter(24, weight: FontWeight.w700)),
            const Spacer(),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: ratio.clamp(0, 1).toDouble(),
                minHeight: 5,
                color: color,
                backgroundColor: AppColors.editBg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.record});

  final LessonRecord record;

  @override
  Widget build(BuildContext context) {
    final score = record.score;
    return MergeSemantics(
      child: ProfileCard(
        padding: const EdgeInsets.fromLTRB(14, 15, 14, 15),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(
                color: AppColors.masteryGreen,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check,
                size: 17,
                color: AppColors.liveDot,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lessonTitle(record),
                    style: pInter(13.5, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    historyTime(record.at),
                    style: pInter(11.5, color: AppColors.mutedInter),
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Completed',
                          style: pInter(
                            11.5,
                            weight: FontWeight.w500,
                            color: AppColors.liveDot,
                          ),
                        ),
                      ),
                      if (score != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.editBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Score: $score%',
                            style: pInter(
                              11.5,
                              weight: FontWeight.w600,
                              color: AppColors.editText,
                            ),
                          ),
                        ),
                    ],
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
