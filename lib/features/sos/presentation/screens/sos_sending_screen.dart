import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/ks_button.dart';
import '../../../../shared/widgets/ks_screen.dart';
import '../providers/sos_providers.dart';
import '../widgets/sos_widgets.dart';
import 'activate_sos_screen.dart';

/// 26 SOS Sending: 5-second countdown with Cancel, then the alert is saved
/// and sent, and the live location screen (27) opens. Each step's status is
/// written out and felt as a vibration, never shown by colour alone.
class SosSendingScreen extends ConsumerStatefulWidget {
  const SosSendingScreen({super.key});

  /// How long "Sent" stays on screen before 27 opens.
  static const Duration showSentFor = Duration(milliseconds: 1200);

  @override
  ConsumerState<SosSendingScreen> createState() => _SosSendingScreenState();
}

class _SosSendingScreenState extends ConsumerState<SosSendingScreen> {
  Timer? _leave;

  SosController get _sos => ref.read(sosControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    // Start here (not on 21) so opening this page always begins a countdown.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !ref.read(sosControllerProvider).isActive) _sos.start();
    });
  }

  @override
  void dispose() {
    _leave?.cancel();
    super.dispose();
  }

  void _cancel() {
    if (_sos.cancel()) context.pop(SosSendingResult.cancelled);
  }

  void _onBack() {
    switch (ref.read(sosControllerProvider).phase) {
      case SosPhase.countdown:
        _cancel();
      case SosPhase.idle:
        context.pop();
      case SosPhase.failed:
      case SosPhase.sent:
        context.pushReplacement(AppRoutes.sosLive);
      case SosPhase.sending:
        showSosMessage(context, 'Your SOS is being sent. Please wait.');
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(sosControllerProvider, (previous, next) {
      if (next.phase == SosPhase.sent && previous?.phase != SosPhase.sent) {
        _leave = Timer(SosSendingScreen.showSentFor, () {
          if (mounted) context.pushReplacement(AppRoutes.sosLive);
        });
      }
    });
    final s = ref.watch(sosControllerProvider);
    final phase = s.phase;
    final failed = phase == SosPhase.failed;

    final (title, subtitle) = switch (phase) {
      SosPhase.countdown || SosPhase.idle => (
        'Sending SOS…',
        'Your guardians will be alerted in '
            '${SosController.countdownSeconds} seconds. Tap Cancel if it was '
            'a mistake.',
      ),
      SosPhase.sending => ('Sending SOS…', 'Alerting your guardians now.'),
      SosPhase.sent => (
        'SOS sent',
        'Your guardians have been alerted. Opening your live location.',
      ),
      SosPhase.failed => (
        'SOS not sent',
        'We could not reach the server. Your alert is saved: try again, '
            'or call Rescue 1122.',
      ),
    };

    final ringChild = switch (phase) {
      SosPhase.countdown || SosPhase.idle => _RingText(
        big: '${s.secondsLeft}',
        small: s.secondsLeft == 1 ? 'second' : 'seconds',
      ),
      SosPhase.sending => const _RingText(icon: Icons.send, small: 'sending'),
      SosPhase.sent => const _RingText(icon: Icons.check, small: 'sent'),
      SosPhase.failed => const _RingText(
        icon: Icons.error_outline,
        small: 'not sent',
      ),
    };

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: KsScreen(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 46),
              const SosHeader(section: 'SOS ALERTS', outfit: true),
              const SizedBox(height: 26),
              Semantics(
                header: true,
                liveRegion: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppText.courier(
                    22,
                    weight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 34),
                child: Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: AppText.courier(13, height: 1.6),
                ),
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.fromLTRB(9, 27, 9, 12),
                decoration: BoxDecoration(
                  color: AppColors.sosPanel,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Semantics(
                      liveRegion: true,
                      child: CountdownRing(
                        fraction: phase == SosPhase.countdown
                            ? s.secondsLeft / SosController.countdownSeconds
                            : 1,
                        child: ringChild,
                      ),
                    ),
                    const SizedBox(height: 26),
                    KsButton(
                      label: switch (phase) {
                        SosPhase.failed => 'Try again',
                        SosPhase.sent => 'Sent',
                        SosPhase.sending => 'Sending…',
                        _ => 'Cancel SOS',
                      },
                      leading: Icon(
                        failed ? Icons.refresh : Icons.close,
                        color: AppColors.sosRedDark,
                        size: 24,
                      ),
                      onPressed: switch (phase) {
                        SosPhase.countdown => _cancel,
                        SosPhase.failed => _sos.retry,
                        _ => null,
                      },
                      color: Colors.white,
                      height: 59,
                      radius: 10,
                      textStyle: AppText.outfit(
                        20,
                        weight: FontWeight.w700,
                        color: AppColors.sosRedDark,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      failed
                          ? 'Phone vibrates 4 times when sending fails'
                          : 'Phone vibrates every second',
                      textAlign: TextAlign.center,
                      style: AppText.outfit(12.5, color: AppColors.mutedOutfit),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              Semantics(
                header: true,
                child: Text(
                  'ALERT STATUS',
                  textAlign: TextAlign.center,
                  style: AppText.courier(
                    15,
                    weight: FontWeight.w700,
                    color: AppColors.ink,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const SizedBox(height: 13),
              _locationRow(s),
              const SizedBox(height: 8),
              _pushRow(s),
              const SizedBox(height: 8),
              _smsRow(s),
              if (failed) ...[
                const SizedBox(height: 16),
                const CallRescueButton(),
              ],
              const Spacer(),
              const SizedBox(height: 24),
              Text(
                'SOS works even when the AI is off.',
                textAlign: TextAlign.center,
                style: AppText.outfit(12.5, color: AppColors.mutedOutfit),
              ),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }
}

const _done = AppColors.liveDot;
const _busy = AppColors.rust;
const _idle = AppColors.mutedOutfit;
const _bad = AppColors.sosRedDark;

Widget _check() => const Icon(Icons.check, color: _done, size: 22);

Widget _locationRow(SosSession s) {
  if (!s.locationChecked) {
    return const SosStatusRow(
      icon: DashedCircle(),
      label: 'Getting your location',
      status: 'Checking',
      statusColor: _busy,
    );
  }
  if (s.fix != null) {
    return SosStatusRow(
      icon: _check(),
      label: 'Location captured',
      status: 'Done',
      statusColor: _done,
    );
  }
  final reason = s.access?.isGranted ?? false
      ? 'No GPS signal yet'
      : (s.access?.problem ?? 'Location is off');
  return SosStatusRow(
    icon: const Icon(Icons.location_off_outlined, color: _bad, size: 21),
    label: '$reason: sending without it',
    status: 'No location',
    statusColor: _bad,
  );
}

Widget _pushRow(SosSession s) {
  if (!s.alertsContacts || s.contacts == 0) {
    return SosStatusRow(
      icon: const Icon(Icons.person_off_outlined, color: _idle, size: 21),
      label: s.alertsContacts
          ? 'No contacts saved to alert'
          : 'Alerts to contacts are off',
      status: 'Skipped',
      statusColor: _idle,
    );
  }
  final label =
      'Push alert to ${s.contacts} '
      '${s.contacts == 1 ? 'guardian' : 'guardians'}';
  return switch (s.phase) {
    SosPhase.countdown || SosPhase.idle => SosStatusRow(
      icon: const DashedCircle(),
      label: label,
      status: 'Waiting',
      statusColor: _busy,
    ),
    SosPhase.sending => SosStatusRow(
      icon: const DashedCircle(),
      label: label,
      status: 'Sending',
      statusColor: _busy,
    ),
    SosPhase.sent => SosStatusRow(
      icon: _check(),
      label: label,
      status: 'Sent',
      statusColor: _done,
    ),
    SosPhase.failed => SosStatusRow(
      icon: const Icon(Icons.error_outline, color: _bad, size: 21),
      label: label,
      status: 'Failed',
      statusColor: _bad,
    ),
  };
}

Widget _smsRow(SosSession s) {
  final noContacts = !s.alertsContacts || s.contacts == 0;
  return SosStatusRow(
    icon: const Icon(Icons.chat_bubble_outline, color: _idle, size: 20),
    label: 'SMS backup if push fails',
    status: noContacts
        ? 'Skipped'
        : s.phase == SosPhase.failed
        ? 'Not sent'
        : 'Ready',
    statusColor: s.phase == SosPhase.failed ? _bad : _idle,
  );
}

class _RingText extends StatelessWidget {
  const _RingText({this.big, this.icon, required this.small});

  final String? big;
  final IconData? icon;
  final String small;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (big != null)
          Text(
            big!,
            style: AppText.outfit(
              48,
              weight: FontWeight.w800,
              color: AppColors.sosRedDark,
              height: 1.05,
            ),
          )
        else
          Icon(icon, size: 40, color: AppColors.sosRedDark),
        const SizedBox(height: 2),
        Text(small, style: AppText.outfit(12, color: AppColors.mutedOutfit)),
      ],
    );
  }
}
