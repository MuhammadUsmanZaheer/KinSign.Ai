import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/ks_button.dart';
import '../../../../shared/widgets/ks_screen.dart';
import '../../domain/recognised_message.dart';
import '../../domain/sign_prediction.dart';
import '../providers/translate_providers.dart';
import '../widgets/translate_widgets.dart';

/// 30 Face-to-Face: one phone between two people. The top half is turned
/// 180° for the hearing person; the bottom half is for the Deaf user.
///
/// Pops with the live caption when "Show caption in sign" is tapped, so
/// Text to Sign (22) can sign it.
class FaceToFaceScreen extends ConsumerStatefulWidget {
  const FaceToFaceScreen({super.key});

  @override
  ConsumerState<FaceToFaceScreen> createState() => _FaceToFaceScreenState();
}

class _FaceToFaceScreenState extends ConsumerState<FaceToFaceScreen> {
  // Sample conversation from the design, shown until someone signs/speaks.
  String _signed = 'I have pain in my stomach since morning.';
  String _speakerName = 'Doctor';
  String _caption = 'Did you eat anything outside yesterday?';
  String? _notice;

  StreamSubscription<SignPrediction>? _signing;
  StreamSubscription<String>? _hearing;
  final List<RecognisedWord> _words = [];

  bool get _isSigning => _signing != null;

  @override
  void dispose() {
    // Cancelling the streams also stops the camera and the microphone.
    _signing?.cancel();
    _hearing?.cancel();
    super.dispose();
  }

  void _toggleSigning() {
    if (_isSigning) {
      _stopSigning();
      return;
    }
    _words.clear();
    setState(() {
      _notice = null;
      _signing = ref
          .read(signRecognizerProvider)
          .start()
          .listen(_onSign, onDone: _stopSigning);
    });
  }

  void _onSign(SignPrediction p) {
    setState(() {
      if (!p.isAccepted) {
        // Never show an unsure word to the hearing person.
        _notice = 'Not sure what you signed. Please sign that word again.';
        return;
      }
      _notice = null;
      _words.add(RecognisedWord.fromPrediction(p));
      _signed = '${RecognisedMessage(_words).sentence}.';
    });
  }

  void _stopSigning() {
    _signing?.cancel();
    ref.read(signRecognizerProvider).stop();
    if (mounted) setState(() => _signing = null);
  }

  /// Hold to reply: the hearing person talks while holding the button.
  void _startHearing() {
    _hearing?.cancel();
    setState(() {
      _speakerName = 'Them';
      _caption = '…';
    });
    _hearing = ref.read(speechToTextProvider).listen().listen((t) {
      if (mounted) setState(() => _caption = t);
    });
  }

  void _stopHearing() {
    _hearing?.cancel();
    _hearing = null;
    ref.read(speechToTextProvider).stop();
  }

  void _readAloud() => ref.read(textToSpeechProvider).speak(_signed);

  @override
  Widget build(BuildContext context) {
    return KsScreen(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Material(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: AppColors.cardBorder),
                ),
                child: IconButton(
                  tooltip: 'Back',
                  constraints: const BoxConstraints.tightFor(
                    width: 47,
                    height: 47,
                  ),
                  onPressed: () => context.canPop()
                      ? context.pop()
                      : context.go(AppRoutes.textToSign),
                  icon: const Icon(Icons.arrow_back, color: AppColors.ink),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Face-to-Face',
                      style: AppText.outfit(
                        23,
                        weight: FontWeight.w700,
                        color: AppColors.brownDeep,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      '·  ONE PHONE, TWO PEOPLE',
                      style: AppText.courier(12, letterSpacing: 0.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          // Top half, turned to face the hearing person across the table.
          Transform.rotate(
            angle: math.pi,
            child: _HearingCard(
              text: _signed,
              onReadAloud: _readAloud,
              onHoldStart: _startHearing,
              onHoldEnd: _stopHearing,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Expanded(child: Divider(color: AppColors.cardBorder)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.swap_vert,
                      size: 16,
                      color: AppColors.mutedOutfit,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Place the phone between you',
                      style: AppText.outfit(11, color: AppColors.mutedOutfit),
                    ),
                  ],
                ),
              ),
              const Expanded(child: Divider(color: AppColors.cardBorder)),
            ],
          ),
          const SizedBox(height: 12),
          _CaptionCard(
            speaker: _speakerName,
            caption: _caption,
            cameraOn: _isSigning,
            notice: _notice,
            onShowInSign: () => context.pop(_caption),
          ),
          const SizedBox(height: 40),
          const Spacer(),
          KsButton(
            label: _isSigning ? 'Stop Signing' : 'Start Signing',
            onPressed: _toggleSigning,
            color: AppColors.peach,
            height: 61,
            textStyle: AppText.outfit(
              19,
              weight: FontWeight.w700,
              color: AppColors.brownDeep,
            ),
          ),
        ],
      ),
    );
  }
}

/// The hearing person's half (drawn the right way up, then rotated).
class _HearingCard extends StatelessWidget {
  const _HearingCard({
    required this.text,
    required this.onReadAloud,
    required this.onHoldStart,
    required this.onHoldEnd,
  });

  final String text;
  final VoidCallback onReadAloud;
  final VoidCallback onHoldStart;
  final VoidCallback onHoldEnd;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.badgeBg,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 20, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'FOR THE HEARING PERSON',
              style: AppText.courier(
                11,
                weight: FontWeight.w700,
                color: AppColors.badgeText,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: Text(
                '"$text"',
                style: AppText.outfit(
                  24.5,
                  weight: FontWeight.w700,
                  color: AppColors.brownDeep,
                  height: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _HoldToReply(onStart: onHoldStart, onEnd: onHoldEnd),
                ),
                const SizedBox(width: 10),
                Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'Read aloud',
                    onPressed: onReadAloud,
                    constraints: const BoxConstraints.tightFor(
                      width: 48,
                      height: 48,
                    ),
                    icon: const Icon(
                      Icons.volume_up_outlined,
                      size: 20,
                      color: AppColors.ink,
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

class _HoldToReply extends StatefulWidget {
  const _HoldToReply({required this.onStart, required this.onEnd});

  final VoidCallback onStart;
  final VoidCallback onEnd;

  @override
  State<_HoldToReply> createState() => _HoldToReplyState();
}

class _HoldToReplyState extends State<_HoldToReply> {
  bool _held = false;

  void _set(bool held) {
    if (held == _held) return;
    setState(() => _held = held);
    held ? widget.onStart() : widget.onEnd();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Hold to reply',
      hint: 'Hold while you speak',
      excludeSemantics: true,
      onTap: () => _set(!_held),
      child: GestureDetector(
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: 46,
          decoration: BoxDecoration(
            color: _held ? AppColors.badgeText : AppColors.terracotta,
            borderRadius: BorderRadius.circular(23),
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.mic_none,
                  size: 18,
                  color: _held ? Colors.white : AppColors.brownDeep,
                ),
                const SizedBox(width: 8),
                Text(
                  _held ? 'Listening…' : 'Hold to reply',
                  style: AppText.outfit(
                    15.5,
                    weight: FontWeight.w700,
                    color: _held ? Colors.white : AppColors.brownDeep,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The Deaf user's half: live caption of what the other person said.
class _CaptionCard extends StatelessWidget {
  const _CaptionCard({
    required this.speaker,
    required this.caption,
    required this.cameraOn,
    required this.notice,
    required this.onShowInSign,
  });

  final String speaker;
  final String caption;
  final bool cameraOn;
  final String? notice;
  final VoidCallback onShowInSign;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'FOR YOU · LIVE CAPTION',
              style: AppText.outfit(
                12,
                weight: FontWeight.w700,
                color: AppColors.linkNavy,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: Text(
                '$speaker: "$caption"',
                style: AppText.outfit(
                  21.5,
                  weight: FontWeight.w700,
                  color: AppColors.brownDeep,
                  height: 1.25,
                ),
              ),
            ),
            const SizedBox(height: 14),
            CameraBox(
              isOn: cameraOn,
              height: 154,
              radius: 14,
              iconSize: 34,
              iconColor: AppColors.muted,
            ),
            const SizedBox(height: 12),
            Text(
              notice ??
                  'Sign your answer. It appears on the top half for the '
                      'hearing person.',
              style: AppText.outfit(
                13,
                color: notice == null
                    ? AppColors.mutedOutfit
                    : AppColors.badgeText,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Semantics(
                button: true,
                child: InkWell(
                  onTap: onShowInSign,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      'Show caption in sign',
                      style: AppText.outfit(
                        13,
                        weight: FontWeight.w600,
                        color: AppColors.badgeText,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
