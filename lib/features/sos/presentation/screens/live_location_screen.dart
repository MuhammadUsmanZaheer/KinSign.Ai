import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/ks_button.dart';
import '../../../../shared/widgets/ks_screen.dart';
import '../../domain/sos_alert.dart';
import '../providers/sos_providers.dart';
import '../widgets/sos_widgets.dart';

/// 27 Live Location.
///
/// User mode (no [alertId]): the user's active SOS. "I'm Safe · Stop
/// Sharing" ends it (Guardian PIN if one is set) and returns to the
/// dashboard. Back leaves the SOS on, so the rest of the app can be used.
///
/// Guardian mode ([alertId] set, opened from 28 "View Location"): the same
/// view, with "I'm on my way" instead of "I'm Safe".
class LiveLocationScreen extends ConsumerStatefulWidget {
  const LiveLocationScreen({super.key, this.alertId});

  final String? alertId;

  bool get guardian => alertId != null;

  @override
  ConsumerState<LiveLocationScreen> createState() => _LiveLocationScreenState();
}

class _LiveLocationScreenState extends ConsumerState<LiveLocationScreen> {
  /// Refreshes "Updated 12 sec ago".
  late final Timer _clock;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }

  Future<void> _imSafe() async {
    final pins = ref.read(pinStoreProvider);
    if (await pins.hasPin()) {
      if (!mounted) return;
      final pin = await askForPin(context, title: 'Enter your Guardian PIN');
      if (pin == null || !mounted) return;
      if (!await pins.verify(pin)) {
        if (mounted) showSosMessage(context, 'Wrong PIN. The SOS is still on.');
        return;
      }
    } else {
      if (!mounted) return;
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.cream,
          title: const Text('Are you safe?'),
          content: const Text(
            'Your SOS will end and your location will stop being shared.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep SOS on'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('I’m safe'),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(sosControllerProvider.notifier).resolve();
    if (!mounted) return;
    context.go(AppRoutes.dashboard);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('SOS ended. Your location is no longer shared.'),
        ),
      );
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(
        widget.guardian ? AppRoutes.guardianHome : AppRoutes.dashboard,
      );
    }
    if (!widget.guardian &&
        ref.read(sosControllerProvider).phase != SosPhase.idle) {
      showSosMessage(
        context,
        'Your SOS is still on. Open SOS and tap “I’m Safe” to stop it.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.alertId ?? ref.watch(sosControllerProvider).alertId;
    final alert = id == null ? null : ref.watch(alertProvider(id)).value;
    if (alert == null) {
      return KsScreen(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  id == null ? 'No active SOS.' : 'Loading…',
                  style: AppText.outfit(18, weight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                TextButton(onPressed: _leave, child: const Text('Back')),
              ],
            ),
          ),
        ),
      );
    }

    final guardian = widget.guardian;
    final me = ref.watch(currentGuardianProvider);
    final onMyWay = alert.acknowledgedBy.contains(me);
    final fix = alert.location;
    final title = guardian
        ? (alert.isActive
              ? '${alert.firstName} needs help'
              : '${alert.firstName} is safe')
        : 'Your guardians can see you';
    final subtitle = !alert.isActive
        ? 'The SOS has ended and the location is no longer shared.'
        : fix == null
        ? (guardian
              ? 'Their location is not available. They were alerted without it.'
              : 'Your guardians were alerted without your location.')
        : 'Location updates every 15 seconds until '
              '${guardian ? 'they are' : 'you are'} safe.';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: KsScreen(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 25),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      AppConstants.appName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.outfit(20, weight: FontWeight.w600),
                    ),
                  ),
                  _StatusPill(active: alert.isActive),
                ],
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 5),
                child: Text(
                  guardian ? '· GUARDIAN VIEW' : '· LIVE LOCATION',
                  style: AppText.courier(13, letterSpacing: 0.4),
                ),
              ),
              const SizedBox(height: 20),
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: AppText.outfit(
                    24,
                    weight: FontWeight.w800,
                    color: AppColors.ink,
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: AppText.outfit(13, color: AppColors.mutedOutfit),
              ),
              const SizedBox(height: 14),
              if (fix != null)
                Stack(
                  children: [
                    SosMap(fix: fix),
                    Positioned(
                      left: 14,
                      right: 14,
                      bottom: 13,
                      child: _PlaceCard(
                        fix: fix,
                        updated: alert.locationUpdatedAt ?? fix.time,
                        now: _now,
                      ),
                    ),
                  ],
                )
              else
                _NoLocation(guardian: guardian, active: alert.isActive),
              const SizedBox(height: 22),
              Semantics(
                header: true,
                child: Text(
                  'Guardians notified',
                  style: AppText.outfit(
                    16,
                    weight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              if (alert.deliveries.isEmpty)
                Text(
                  'No guardians were notified: no contacts are saved. '
                  'Call Rescue 1122 if you need help.',
                  style: AppText.outfit(14, color: AppColors.mutedOutfit),
                ),
              for (final (i, d) in alert.deliveries.indexed)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : 9),
                  child: _GuardianRow(delivery: d),
                ),
              const Spacer(),
              const SizedBox(height: 24),
              if (!guardian && alert.isActive)
                KsButton(
                  label: 'I’m Safe · Stop Sharing',
                  onPressed: _imSafe,
                  color: AppColors.success,
                  height: 57,
                  radius: 28,
                  textStyle: AppText.outfit(
                    18,
                    weight: FontWeight.w700,
                    color: AppColors.safeText,
                  ),
                )
              else if (guardian && alert.isActive)
                KsButton(
                  label: onMyWay ? 'You’re on your way ✓' : 'I’m on my way',
                  onPressed: onMyWay
                      ? null
                      : () => ref
                            .read(alertRepositoryProvider)
                            .acknowledge(alert.id, me),
                  color: AppColors.success,
                  height: 57,
                  radius: 28,
                  textStyle: AppText.outfit(
                    18,
                    weight: FontWeight.w700,
                    color: AppColors.safeText,
                  ),
                ),
              const SizedBox(height: 11),
              const CallRescueButton(),
              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final fg = active ? Colors.white : AppColors.brownDeep;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 14, 6),
      decoration: BoxDecoration(
        color: active ? AppColors.sosRedDark : AppColors.quizOption,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 7),
          Text(
            active ? 'SOS ACTIVE' : 'SOS ENDED',
            style: AppText.outfit(13, weight: FontWeight.w700, color: fg),
          ),
        ],
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({
    required this.fix,
    required this.updated,
    required this.now,
  });

  final LocationFix fix;
  final DateTime updated;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 9, 12, 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.location_on_outlined,
            color: AppColors.phoneIcon,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fix.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.outfit(
                    13.5,
                    weight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  'Updated ${ago(updated, now)} · accuracy '
                  '${fix.accuracy.round()} m',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.outfit(11.5, color: AppColors.mutedOutfit),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NoLocation extends ConsumerWidget {
  const _NoLocation({required this.guardian, required this.active});

  final bool guardian;
  final bool active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = ref.watch(locationAccessProvider).value;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.mapLand,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.location_off_outlined,
            size: 40,
            color: AppColors.mutedOutfit,
          ),
          const SizedBox(height: 8),
          Text(
            'Location unavailable',
            style: AppText.outfit(16, weight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            guardian
                ? 'Ask them where they are, or call Rescue 1122.'
                : '${access?.problem ?? 'Location is off'}. '
                      'Your SOS was still sent.',
            textAlign: TextAlign.center,
            style: AppText.outfit(13.5, color: AppColors.mutedOutfit),
          ),
          if (!guardian && active && !(access?.isGranted ?? false)) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => askForLocation(context, ref),
              child: const Text('Turn on location'),
            ),
          ],
        ],
      ),
    );
  }
}

class _GuardianRow extends StatelessWidget {
  const _GuardianRow({required this.delivery});

  final GuardianDelivery delivery;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (delivery.state) {
      DeliveryState.push ||
      DeliveryState.seen ||
      DeliveryState.onTheWay => (AppColors.masteryGreen, AppColors.masteryBar),
      DeliveryState.sms => (AppColors.chipBg, AppColors.mutedOutfit),
      DeliveryState.pending => (AppColors.warnBg, AppColors.warnText),
      DeliveryState.failed => (AppColors.badgeBg, AppColors.sosRedDark),
    };
    return Semantics(
      container: true,
      liveRegion: true,
      label: '${delivery.name}: ${delivery.state.label}',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 58),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 37,
              height: 37,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.badgeBg,
                shape: BoxShape.circle,
              ),
              child: Text(
                delivery.name.characters.first.toUpperCase(),
                style: AppText.outfit(16, weight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Text(
                delivery.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.outfit(
                  15.5,
                  weight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                delivery.state.label,
                style: AppText.outfit(12.5, weight: FontWeight.w700, color: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
