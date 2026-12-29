import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/ks_button.dart';
import '../../../../shared/widgets/ks_screen.dart';
import '../../domain/sos_alert.dart';
import '../providers/sos_providers.dart';
import '../widgets/sos_widgets.dart';

/// 21 Activate SOS. Swipe the red button up (or press and hold it) -> 26.
/// "MANAGE EMERGENCY CONTACTS" -> 17.
class ActivateSosScreen extends ConsumerWidget {
  const ActivateSosScreen({super.key});

  Future<void> _activate(BuildContext context, WidgetRef ref) async {
    final session = ref.read(sosControllerProvider);
    if (session.phase == SosPhase.sent || session.phase == SosPhase.failed) {
      await context.push(AppRoutes.sosLive);
      return;
    }
    final result = await context.push<String>(AppRoutes.sosSending);
    if (result == SosSendingResult.cancelled && context.mounted) {
      showSosMessage(context, 'SOS cancelled. No one was alerted.');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(sosSettingsProvider);
    final contacts = ref.watch(contactsProvider);
    final session = ref.watch(sosControllerProvider);
    final access = ref.watch(locationAccessProvider).value;
    final history = [
      for (final a in ref.watch(userAlertsProvider).value ?? const <SosAlert>[])
        if (!a.isActive) a,
    ].take(2).toList();

    final mono = AppText.robotoMono(14, color: AppColors.slate, height: 1.45);
    final notices = <Widget>[
      if (session.phase == SosPhase.sent || session.phase == SosPhase.failed)
        SosNotice(
          icon: Icons.sos_outlined,
          text: 'Your SOS is on. Your location is being shared.',
          action: 'Open',
          onAction: () => context.push(AppRoutes.sosLive),
        ),
      if (contacts.isEmpty)
        SosNotice(
          icon: Icons.person_off_outlined,
          text:
              'No emergency contacts saved. SOS will still share your '
              'location, but nobody will be alerted.',
          action: 'Add',
          onAction: () => context.push(AppRoutes.sosSettings),
        )
      else if (!settings.sendToContacts)
        SosNotice(
          icon: Icons.notifications_off_outlined,
          text: 'Alerts to your contacts are off in SOS settings.',
          action: 'Settings',
          onAction: () => context.push(AppRoutes.sosSettings),
        ),
      if (access != null && !access.isGranted)
        SosNotice(
          icon: Icons.location_off_outlined,
          text:
              '${access.problem}. Your SOS will be sent without your '
              'location.',
          action: 'Allow',
          onAction: () => askForLocation(context, ref),
        ),
    ];

    return KsScreen(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 30),
            child: SosHeader(section: 'SOS ALERTS'),
          ),
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text(
              'Activate SOS Alert',
              textAlign: TextAlign.center,
              style: AppText.robotoMono(
                24,
                weight: FontWeight.w700,
                color: AppColors.brown,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 66),
            child: Text(
              'Swipe up to immediately notify your saved emergency contacts.',
              textAlign: TextAlign.center,
              style: mono,
            ),
          ),
          for (final notice in notices)
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 24, 0),
              child: notice,
            ),
          const SizedBox(height: 32),
          Container(
            height: 230,
            margin: const EdgeInsets.fromLTRB(22, 0, 27, 0),
            decoration: BoxDecoration(
              color: AppColors.sosPanel,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Image.asset(
                      AppAssets.sosSiren,
                      width: 119,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
                Positioned(
                  left: 5,
                  right: 10,
                  bottom: 14,
                  child: SwipeToSos(
                    travel: 140,
                    onActivate: () => _activate(context, ref),
                  ),
                ),
              ],
            ),
          ),
          if (settings.showEmergencyNumbers)
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 16, 27, 0),
              child: EmergencyNumberButtons(numbers: settings.numbers),
            ),
          const SizedBox(height: 40),
          Semantics(
            header: true,
            child: Text(
              'LAST ALERT SENT!',
              textAlign: TextAlign.center,
              style: AppText.robotoMono(
                24,
                weight: FontWeight.w700,
                color: AppColors.brown,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (history.isEmpty)
            Text(
              'No alerts sent yet.',
              textAlign: TextAlign.center,
              style: AppText.nunito(15, color: AppColors.muted),
            ),
          for (final (i, alert) in history.indexed)
            Padding(
              padding: EdgeInsets.fromLTRB(39, i == 0 ? 0 : 17, 24, 0),
              child: _HistoryRow(alert: alert),
            ),
          const Spacer(),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.fromLTRB(34, 0, 24, 20),
            child: KsButton(
              label: 'MANAGE EMERGENCY CONTACTS',
              onPressed: () => context.push(AppRoutes.sosSettings),
              color: AppColors.peach,
              textStyle: AppText.nunito(
                16.5,
                weight: FontWeight.w700,
                color: AppColors.brownDeep,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Result 26 returns to 21.
abstract final class SosSendingResult {
  static const String cancelled = 'cancelled';
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.alert});

  final SosAlert alert;

  @override
  Widget build(BuildContext context) {
    final text =
        '${alertTime(alert.time)} - Alerts Sent to ${alert.contactsCount} '
        '${alert.contactsCount == 1 ? 'Contact' : 'Contacts'}';
    return Semantics(
      label: '$text. Resolved.',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 74),
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        decoration: BoxDecoration(
          color: AppColors.quizOption,
          borderRadius: BorderRadius.circular(37),
        ),
        child: Row(
          children: [
            const Text('🕒', style: TextStyle(fontSize: 18)),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: AppText.nunito(
                  16.5,
                  weight: FontWeight.w700,
                  color: AppColors.brownDeep,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 27,
              height: 27,
              decoration: BoxDecoration(
                color: AppColors.sosCheck,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 22),
            ),
          ],
        ),
      ),
    );
  }
}
