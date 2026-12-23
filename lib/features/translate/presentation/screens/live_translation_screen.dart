import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/ks_button.dart';
import '../../../../shared/widgets/ks_screen.dart';
import '../../../profile_settings/presentation/providers/profile_providers.dart';
import '../../domain/recognised_message.dart';
import '../../domain/sign_prediction.dart';
import '../providers/translate_providers.dart';
import '../widgets/hand_guide.dart';
import '../widgets/translate_widgets.dart';

/// 15 Live Translation (sign -> text/voice) and, when the AI is not sure,
/// 29 Sign Again. Both are states of this one screen.
///
/// The camera runs only while this tab is visible.
class LiveTranslationScreen extends ConsumerStatefulWidget {
  const LiveTranslationScreen({super.key});

  @override
  ConsumerState<LiveTranslationScreen> createState() =>
      _LiveTranslationScreenState();
}

class _LiveTranslationScreenState extends ConsumerState<LiveTranslationScreen> {
  final List<RecognisedWord> _words = [];
  StreamSubscription<SignPrediction>? _sub;

  /// Set when the last sign was below [SignPrediction.minConfidence]:
  /// the screen shows the Sign Again state (29).
  SignPrediction? _unsure;
  SignPrediction? _last;
  bool _cameraOn = false;

  /// The user turned the camera off themselves; don't turn it back on.
  bool _userStopped = false;
  bool _visible = false;
  bool _reviewing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Hidden tabs have tickers disabled (see MainShell).
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible == _visible) return;
    _visible = visible;
    if (visible && !_userStopped && !_reviewing && _unsure == null) {
      _startCamera();
    } else if (!visible) {
      _stopCamera();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _startCamera() {
    _sub?.cancel();
    _sub = ref.read(signRecognizerProvider).start().listen(_onPrediction);
    setState(() => _cameraOn = true);
  }

  void _stopCamera() {
    _sub?.cancel();
    _sub = null;
    ref.read(signRecognizerProvider).stop();
    if (mounted) setState(() => _cameraOn = false);
  }

  void _toggleCamera() {
    if (_cameraOn) {
      _userStopped = true;
      _stopCamera();
    } else {
      _userStopped = false;
      setState(() => _unsure = null);
      _startCamera();
    }
  }

  void _onPrediction(SignPrediction p) {
    if (!p.isAccepted) {
      // Never show a word the model is unsure about: ask to sign again.
      _stopCamera();
      setState(() => _unsure = p);
      return;
    }
    setState(() {
      _last = p;
      _words.add(RecognisedWord.fromPrediction(p));
    });
  }

  void _tryAgain() {
    setState(() => _unsure = null);
    _startCamera();
  }

  void _pickSuggestion(String word) {
    setState(() {
      _words.add(RecognisedWord(text: word));
      _last = SignPrediction(word: word, confidence: 1);
      _unsure = null;
    });
    _startCamera();
  }

  /// The words as a sentence. Questions get a "?" (the design shows
  /// "Hello how are you?"); a greeting may come before the question word.
  String get _sentence {
    final s = RecognisedMessage(_words).sentence;
    const questionWords = {'how', 'what', 'where', 'when', 'why', 'who'};
    final opening = s.toLowerCase().split(' ').take(2);
    return opening.any(questionWords.contains) ? '$s?' : s;
  }

  /// "Translate to Speech": opens 31 Review & Speak, or speaks straight
  /// away when "Review text before speaking" is off in 12 App Settings.
  Future<void> _translateToSpeech() async {
    if (ref.read(appSettingsProvider).reviewBeforeSpeaking) {
      return _openReview();
    }
    final text = _sentence;
    setState(() {
      _words.clear();
      _last = null;
    });
    await ref.read(textToSpeechProvider).speak(text);
  }

  Future<void> _openReview() async {
    _reviewing = true;
    _stopCamera();
    await context.push(
      AppRoutes.reviewSpeak,
      extra: RecognisedMessage(List.of(_words)),
    );
    if (!mounted) return;
    _reviewing = false;
    setState(() {
      _words.clear();
      _last = null;
    });
    if (_visible && !_userStopped) _startCamera();
  }

  void _speak() {
    if (_words.isEmpty) return;
    ref.read(textToSpeechProvider).speak(_sentence);
  }

  void _copy() {
    if (_words.isEmpty) return;
    Clipboard.setData(ClipboardData(text: _sentence));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Text copied')));
  }

  @override
  Widget build(BuildContext context) {
    final unsure = _unsure;
    final look = unsure == null ? TranslateLook.nunito : TranslateLook.outfit;
    final outfit = look.isOutfit;
    final side = outfit ? 37.0 : 36.5;

    return KsScreen(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TranslateHeader(
            section: outfit
                ? 'REAL-TIME TRANSLATION'
                : 'REAL-TIME TRANSLATION.',
            look: look,
            showLogo: !outfit,
            onSkip: () => context.go(AppRoutes.dashboard),
          ),
          SizedBox(height: outfit ? 20 : 46),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Live Camera Feed',
              textAlign: TextAlign.center,
              style: look.sans(outfit ? 27 : 26, weight: FontWeight.w700),
            ),
          ),
          SizedBox(height: outfit ? 14 : 34),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: side),
            child: CameraBox(
              isOn: _cameraOn,
              height: outfit ? 225 : 234,
              radius: outfit ? 16 : 20,
              iconSize: unsure == null ? 70 : 0,
              onTap: unsure == null ? _toggleCamera : null,
              showStatus: unsure == null,
              overlay: unsure == null
                  ? null
                  : Positioned.fill(
                      child: HandGuide(confidence: unsure.confidence),
                    ),
            ),
          ),
          SizedBox(height: outfit ? 23 : 33),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: outfit ? 41 : 60),
            child: TranslatePanel(
              title: 'Translated Text (Sign\nLanguage to Text)',
              look: look,
              radius: outfit ? 22 : 25,
              titlePadding: outfit
                  ? const EdgeInsets.fromLTRB(16, 16, 16, 12)
                  : const EdgeInsets.fromLTRB(16, 18, 16, 12),
              child: unsure == null
                  ? _ResultBody(
                      sentence: _sentence,
                      last: _last,
                      cameraOn: _cameraOn,
                      onSpeak: _words.isEmpty ? null : _speak,
                      onCopy: _words.isEmpty ? null : _copy,
                    )
                  : _SignAgainBody(prediction: unsure, onPick: _pickSuggestion),
            ),
          ),
          SizedBox(height: outfit ? 47 : 32),
          const Spacer(),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: side),
            child: unsure == null
                ? KsButton(
                    label: 'Translate to Speech',
                    onPressed: _words.isEmpty ? null : _translateToSpeech,
                    color: AppColors.peach,
                    height: 60,
                    textStyle: AppText.nunito(
                      17.5,
                      weight: FontWeight.w700,
                      color: AppColors.brown,
                    ),
                  )
                : KsButton(
                    label: 'Try Again',
                    onPressed: _tryAgain,
                    color: AppColors.peach,
                    height: 60,
                    textStyle: AppText.outfit(
                      19,
                      weight: FontWeight.w700,
                      color: AppColors.brownDeep,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Body of the result card on screen 15.
class _ResultBody extends StatelessWidget {
  const _ResultBody({
    required this.sentence,
    required this.last,
    required this.cameraOn,
    required this.onSpeak,
    required this.onCopy,
  });

  final String sentence;
  final SignPrediction? last;
  final bool cameraOn;
  final VoidCallback? onSpeak;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final last = this.last;
    final status = last != null
        ? '${last.word}  ·  ${(last.confidence * 100).round()}%'
        : cameraOn
        ? 'Watching your hands…'
        : 'Tap the camera to start';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Grey strip: the last sign seen and how sure the AI was.
        Container(
          constraints: const BoxConstraints(minHeight: 78),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.panelGrey,
            borderRadius: BorderRadius.circular(40),
          ),
          child: Semantics(
            liveRegion: true,
            child: Text(
              status,
              textAlign: TextAlign.center,
              style: AppText.robotoMono(13, color: AppColors.muted),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Semantics(
            liveRegion: true,
            child: Text(
              sentence.isEmpty ? 'Start signing…' : sentence,
              textAlign: TextAlign.center,
              style: AppText.nunito(
                24,
                weight: FontWeight.w800,
                color: sentence.isEmpty ? AppColors.muted : AppColors.brown,
                height: 1.25,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 18, 12, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                tooltip: 'Speak text',
                onPressed: onSpeak,
                icon: const Icon(Icons.volume_up_outlined),
                iconSize: 22,
                color: AppColors.ink,
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                tooltip: 'Copy text',
                onPressed: onCopy,
                icon: const Icon(Icons.copy_outlined),
                iconSize: 24,
                color: AppColors.ink,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Body of the result card on screen 29 (AI not sure).
class _SignAgainBody extends StatelessWidget {
  const _SignAgainBody({required this.prediction, required this.onPick});

  final SignPrediction prediction;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final suggestions = prediction.alternatives.take(3).toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
      child: Column(
        children: [
          const Icon(Icons.refresh, size: 30, color: AppColors.badgeText),
          const SizedBox(height: 10),
          Semantics(
            liveRegion: true,
            child: Text(
              'Please sign again',
              textAlign: TextAlign.center,
              style: AppText.outfit(
                22,
                weight: FontWeight.w700,
                color: AppColors.brownDeep,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Keep both hands inside the frame and face the light.',
            textAlign: TextAlign.center,
            style: AppText.outfit(
              13,
              color: AppColors.mutedOutfit,
              height: 1.4,
            ),
          ),
          if (suggestions.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'Did you mean?',
              style: AppText.outfit(
                12,
                weight: FontWeight.w600,
                color: AppColors.brownDeep,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                for (final word in suggestions)
                  WordChip(
                    label: word,
                    onTap: () => onPick(word),
                    semanticLabel: 'Use $word',
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
