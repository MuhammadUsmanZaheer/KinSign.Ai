import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../sos/data/mock_alert_repository.dart';
import '../../../sos/domain/sos_alert.dart';
import '../../../sos/presentation/providers/sos_providers.dart';
import '../../../sos/presentation/widgets/sos_widgets.dart';

/// Learning summary of the person the guardian looks after (28).
/// TODO(firebase): read users/{uid}/progress of the linked user.
final guardianLearningProvider =
    Provider<({String userName, String course, String streak, String quiz})>(
      (ref) => (
        userName: MockAlertRepository.demoUserName,
        course: '75%',
        streak: '7 Days',
        quiz: '4/5',
      ),
    );

/// 28 Guardian Home: an active SOS from the person they look after
/// ("View Location" -> 27 in guardian mode, "I'm on my way" acknowledges it),
/// their learning, and recent alerts.
class GuardianHomeScreen extends ConsumerWidget {
  const GuardianHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentGuardianProvider);
    final learning = ref.watch(guardianLearningProvider);
    final alerts = ref.watch(guardianAlertsProvider).value ?? const [];
    final active = alerts.where((a) => a.isActive).firstOrNull;
    final recent = alerts.where((a) => !a.isActive).take(3).toList();
    final firstName = learning.userName.split(' ').first;

    return Scaffold(
      backgroundColor: AppColors.cream,
      bottomNavigationBar: const _GuardianNavBar(),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 25, 20, 24),
          children: [
            Row(
              children: [
                const SizedBox(width: 1),
                Flexible(
                  child: Text(
                    AppConstants.appName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.outfit(15, color: AppColors.slate),
                  ),
                ),
                const SizedBox(width: 15),
                Text(
                  'GUARDIAN',
                  style: AppText.outfit(
                    15,
                    weight: FontWeight.w700,
                    color: AppColors.headerNavy,
                    letterSpacing: 0.3,
                  ),
                ),
                const Spacer(),
                _BellButton(
                  alert: active,
                  onTap: () => active == null
                      ? showSosMessage(context, 'No new alerts.')
                      : context.push(AppRoutes.guardianAlertPath(active.id)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Semantics(
              header: true,
              child: Text(
                'HELLO, ${me.toUpperCase()}',
                style: AppText.outfit(
                  25,
                  weight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 5),
              child: Text(
                'You are guardian for ${learning.userName}',
                style: AppText.outfit(14, color: AppColors.slate),
              ),
            ),
            const SizedBox(height: 18),
            if (active != null)
              _AlertCard(alert: active, me: me)
            else
              _AllClearCard(name: firstName),
            const SizedBox(height: 17),
            _LearningCard(
              name: firstName,
              course: learning.course,
              streak: learning.streak,
              quiz: learning.quiz,
            ),
            const SizedBox(height: 22),
            Semantics(
              header: true,
              child: Text(
                'Recent alerts',
                style: AppText.outfit(
                  16,
                  weight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ),
            const SizedBox(height: 9),
            if (recent.isEmpty)
              Text(
                'No past alerts.',
                style: AppText.outfit(14, color: AppColors.mutedOutfit),
              ),
            for (final (i, a) in recent.indexed)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 9),
                child: _RecentRow(alert: a),
              ),
          ],
        ),
      ),
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({required this.alert, required this.onTap});

  final SosAlert? alert;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = alert == null ? 'Alerts, none new' : 'Alerts, 1 new SOS';
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: 'Alerts',
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: SizedBox.square(
              dimension: 44,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(
                    Icons.notifications_none,
                    color: AppColors.ink,
                    size: 24,
                  ),
                  if (alert != null)
                    Positioned(
                      top: 8,
                      right: 9,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: AppColors.sosRedDark,
                          shape: BoxShape.circle,
                        ),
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

class _AlertCard extends ConsumerWidget {
  const _AlertCard({required this.alert, required this.me});

  final SosAlert alert;
  final String me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onMyWay = alert.acknowledgedBy.contains(me);
    final place = alert.location?.label ?? 'Location unavailable';
    final white = AppText.outfit(
      15,
      weight: FontWeight.w700,
      color: Colors.white,
    );
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(24),
    );
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(17, 16, 17, 16),
        decoration: BoxDecoration(
          color: AppColors.sosRedDark,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.white,
                  size: 26,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${alert.firstName} sent an SOS',
                    style: white.copyWith(fontSize: 19),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${ago(alert.time, DateTime.now())} · $place',
              style: AppText.outfit(13.5, color: Colors.white),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  flex: 151,
                  child: SizedBox(
                    height: 47,
                    child: FilledButton(
                      onPressed: () =>
                          context.push(AppRoutes.guardianAlertPath(alert.id)),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.sosRedDark,
                        shape: buttonShape,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: FittedBox(
                        child: Text(
                          'View Location',
                          style: white.copyWith(color: AppColors.sosRedDark),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 165,
                  child: SizedBox(
                    height: 47,
                    child: OutlinedButton(
                      onPressed: onMyWay
                          ? null
                          : () => ref
                                .read(alertRepositoryProvider)
                                .acknowledge(alert.id, me),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        disabledForegroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white),
                        shape: buttonShape,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: FittedBox(
                        child: Text(
                          onMyWay ? 'On my way ✓' : 'I’m on my way',
                          style: white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AllClearCard extends StatelessWidget {
  const _AllClearCard({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(17, 18, 17, 18),
      decoration: BoxDecoration(
        color: AppColors.masteryGreen,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified_outlined, color: AppColors.masteryBar),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'All clear. $name has no active SOS.',
              style: AppText.outfit(
                16,
                weight: FontWeight.w600,
                color: AppColors.safeText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LearningCard extends StatelessWidget {
  const _LearningCard({
    required this.name,
    required this.course,
    required this.streak,
    required this.quiz,
  });

  final String name;
  final String course;
  final String streak;
  final String quiz;

  @override
  Widget build(BuildContext context) {
    Widget tile(String value, String label) => Expanded(
      child: Container(
        height: 61,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.guardianTile,
          borderRadius: BorderRadius.circular(10),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: AppText.outfit(
                  18,
                  weight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              Text(
                label,
                style: AppText.outfit(12, color: AppColors.brownDeep),
              ),
            ],
          ),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(17, 17, 17, 17),
      decoration: BoxDecoration(
        color: AppColors.roleMute,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 49,
                height: 49,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  name.characters.first,
                  style: AppText.outfit(
                    17,
                    weight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$name’s Learning',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.outfit(
                        19,
                        weight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      'Deaf User · active today',
                      style: AppText.outfit(13, color: AppColors.brownDeep),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              tile(course, 'Course 1'),
              const SizedBox(width: 9),
              tile(streak, 'Streak'),
              const SizedBox(width: 9),
              tile(quiz, 'Last quiz'),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecentRow extends StatelessWidget {
  const _RecentRow({required this.alert});

  final SosAlert alert;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 45),
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.schedule, size: 19, color: AppColors.mutedOutfit),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              alertTime(alert.time, dot: true),
              style: AppText.outfit(14, color: AppColors.ink),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.masteryGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Resolved',
              style: AppText.outfit(
                12.5,
                weight: FontWeight.w700,
                color: AppColors.masteryBar,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Guardian app tabs. Only Home exists so far.
class _GuardianNavBar extends StatelessWidget {
  const _GuardianNavBar();

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.home_outlined, 'Home'),
      (Icons.notifications_none, 'Alerts'),
      (Icons.bar_chart, 'Progress'),
      (Icons.person_outline, 'Profile'),
    ];
    return Container(
      color: AppColors.masteryBg,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 74,
          child: Row(
            children: [
              for (final (i, (icon, label)) in items.indexed)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == 0,
                    label: label,
                    excludeSemantics: true,
                    child: InkWell(
                      onTap: i == 0
                          ? null
                          : () => showSosMessage(
                              context,
                              '$label for guardians is coming soon.',
                            ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            icon,
                            size: 26,
                            color: i == 0
                                ? AppColors.rust
                                : AppColors.mutedOutfit,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            label,
                            style: AppText.outfit(
                              12.5,
                              weight: i == 0
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: i == 0
                                  ? AppColors.rust
                                  : AppColors.mutedOutfit,
                            ),
                          ),
                        ],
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
