import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/ks_button.dart';
import '../../../../shared/widgets/ks_screen.dart';
import '../../domain/sign_sequence.dart';
import '../providers/translate_providers.dart';
import '../widgets/translate_widgets.dart';

/// 22 Text to Sign: typed or spoken text is shown as PSL signs. Words in the
/// starter vocabulary show their sign; other words are fingerspelled.
class TextToSignScreen extends ConsumerStatefulWidget {
  const TextToSignScreen({super.key});

  @override
  ConsumerState<TextToSignScreen> createState() => _TextToSignScreenState();
}

class _TextToSignScreenState extends ConsumerState<TextToSignScreen> {
  final _text = TextEditingController(
    text: 'Nice to meet you, how can I help?',
  );

  List<SignStep> _steps = const [];
  int _current = -1;
  Timer? _timer;

  StreamSubscription<String>? _listening;

  bool get _playing => _timer != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Stop playing and listening when the user leaves this tab.
    if (!TickerMode.valuesOf(context).enabled) {
      _stopPlaying();
      _stopListening();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _listening?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _convert() {
    if (_playing) {
      _stopPlaying();
      return;
    }
    FocusScope.of(context).unfocus();
    final steps = toSignSteps(_text.text, ref.read(signVocabularyProvider));
    if (steps.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Type or speak a message first')),
        );
      return;
    }
    setState(() {
      _steps = steps;
      _current = 0;
    });
    _scheduleNext();
  }

  void _scheduleNext() {
    final step = _steps[_current];
    final duration = step is WordSign
        ? const Duration(milliseconds: 1600)
        : const Duration(milliseconds: 750);
    _timer = Timer(duration, () {
      if (!mounted) return;
      if (_current + 1 >= _steps.length) {
        setState(() => _timer = null);
        return;
      }
      setState(() => _current++);
      _scheduleNext();
    });
  }

  void _stopPlaying() {
    _timer?.cancel();
    if (mounted) setState(() => _timer = null);
  }

  void _toggleListening() {
    if (_listening != null) {
      _stopListening();
      return;
    }
    _stopPlaying();
    final stt = ref.read(speechToTextProvider);
    setState(() {
      _listening = stt.listen().listen(
        (transcript) => _text.text = transcript,
        onDone: () {
          if (!mounted) return;
          setState(() => _listening = null);
          _convert();
        },
      );
    });
  }

  void _stopListening() {
    _listening?.cancel();
    ref.read(speechToTextProvider).stop();
    if (mounted) setState(() => _listening = null);
  }

  Future<void> _openFaceToFace() async {
    _stopPlaying();
    _stopListening();
    final caption = await context.push<String>(AppRoutes.faceToFace);
    if (!mounted || caption == null || caption.isEmpty) return;
    _text.text = caption;
    _convert();
  }

  @override
  Widget build(BuildContext context) {
    final listening = _listening != null;
    return KsScreen(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TranslateHeader(
            section: 'TEXT TO SIGN',
            sectionIndent: 20,
            onSkip: () => context.go(AppRoutes.dashboard),
            sectionTrailing: IconButton(
              tooltip: 'Switch to sign to text',
              onPressed: () => context.go(AppRoutes.translate),
              icon: const Icon(Icons.swap_horiz, color: AppColors.slate),
              iconSize: 20,
              visualDensity: VisualDensity.compact,
            ),
          ),
          const SizedBox(height: 36),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Text to Sign Avatar',
              textAlign: TextAlign.center,
              style: AppText.nunito(
                26,
                weight: FontWeight.w700,
                color: AppColors.brown,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Spoken words in clear sign language',
              textAlign: TextAlign.center,
              style: AppText.robotoMono(13),
            ),
          ),
          const SizedBox(height: 22),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 263),
              child: _SignFrame(
                step: _current >= 0 ? _steps[_current] : null,
                position: _current,
                total: _steps.length,
              ),
            ),
          ),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 51),
            child: TranslatePanel(
              title: 'Type or Speak Message',
              titlePadding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    constraints: const BoxConstraints(minHeight: 70),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.panelGrey,
                      borderRadius: BorderRadius.circular(37),
                    ),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        listening
                            ? 'Listening…'
                            : 'Type below or tap the mic to speak',
                        textAlign: TextAlign.center,
                        style: AppText.robotoMono(
                          12.5,
                          color: listening
                              ? AppColors.terracotta
                              : AppColors.muted,
                        ),
                      ),
                    ),
                  ),
                  Stack(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 4, 40, 10),
                        child: TextField(
                          controller: _text,
                          minLines: 2,
                          maxLines: 4,
                          textAlign: TextAlign.center,
                          textCapitalization: TextCapitalization.sentences,
                          style: AppText.nunito(
                            23,
                            weight: FontWeight.w800,
                            color: AppColors.brown,
                            height: 1.3,
                          ),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Type a message',
                            hintStyle: AppText.nunito(
                              20,
                              weight: FontWeight.w700,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 6,
                        bottom: 8,
                        child: IconButton(
                          tooltip: listening
                              ? 'Stop listening'
                              : 'Speak message',
                          onPressed: _toggleListening,
                          icon: Icon(
                            listening
                                ? Icons.stop_circle_outlined
                                : Icons.mic_none,
                            size: 28,
                            color: listening
                                ? AppColors.terracotta
                                : AppColors.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 36.5),
            child: KsButton(
              label: _playing ? 'Stop' : 'Convert to Sign Language',
              onPressed: _convert,
              color: AppColors.peach,
              height: 60,
              textStyle: AppText.nunito(
                17.5,
                weight: FontWeight.w700,
                color: AppColors.brown,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              onPressed: _openFaceToFace,
              icon: const Icon(
                Icons.people_alt_outlined,
                color: AppColors.badgeText,
                size: 20,
              ),
              label: Text(
                'Face-to-face',
                style: AppText.nunito(
                  15,
                  weight: FontWeight.w700,
                  color: AppColors.badgeText,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The framed picture that shows the current sign.
class _SignFrame extends StatelessWidget {
  const _SignFrame({
    required this.step,
    required this.position,
    required this.total,
  });

  final SignStep? step;
  final int position;
  final int total;

  @override
  Widget build(BuildContext context) {
    final step = this.step;
    final Widget content;
    final String semantics;
    switch (step) {
      case null:
        content = _framed(
          Image.asset(AppAssets.signHello, fit: BoxFit.contain),
        );
        semantics = 'Sign for hello';
      case WordSign(:final word, :final asset):
        content = _framed(Image.asset(asset, fit: BoxFit.contain));
        semantics = 'Sign for $word';
      case LetterSign(:final letter, :final word, :final index):
        content = _Fingerspelling(letter: letter, word: word, index: index);
        semantics = 'Fingerspelling ${word.toUpperCase()}, letter $letter';
    }
    return Semantics(
      image: true,
      liveRegion: true,
      label: total > 0
          ? '$semantics. Sign ${position + 1} of $total'
          : semantics,
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: 540 / 554,
        child: Stack(
          children: [
            Positioned.fill(child: Image.asset(AppAssets.avatarFrame)),
            // The white area inside the frame.
            Positioned.fill(
              child: FractionallySizedBox(
                alignment: const Alignment(-0.14, -0.06),
                widthFactor: 0.86,
                heightFactor: 0.84,
                child: content,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Word signs use the same size as the design's HELLO picture.
  static Widget _framed(Widget image) =>
      FractionallySizedBox(widthFactor: 0.62, heightFactor: 0.82, child: image);
}

/// One fingerspelled letter, with the whole word below it.
///
/// TODO(signs): show the PSL fingerspelling handshape picture for each
/// letter (assets/sign_clips/letters/) instead of the printed letter.
class _Fingerspelling extends StatelessWidget {
  const _Fingerspelling({
    required this.letter,
    required this.word,
    required this.index,
  });

  final String letter;
  final String word;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Text(
            'FINGERSPELLING',
            style: AppText.robotoMono(10, letterSpacing: 1.2),
          ),
          Expanded(
            child: FittedBox(
              child: Text(
                letter,
                style: AppText.nunito(
                  120,
                  weight: FontWeight.w800,
                  color: AppColors.terracotta,
                ),
              ),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text.rich(
              TextSpan(
                children: [
                  for (var i = 0; i < word.length; i++)
                    TextSpan(
                      text: word[i].toUpperCase(),
                      style: AppText.robotoMono(
                        16,
                        weight: i == index ? FontWeight.w700 : FontWeight.w500,
                        color: i == index ? AppColors.brown : AppColors.muted,
                        letterSpacing: 3,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
