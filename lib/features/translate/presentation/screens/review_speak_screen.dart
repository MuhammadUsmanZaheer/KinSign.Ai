import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/ks_button.dart';
import '../../../../shared/widgets/ks_screen.dart';
import '../../domain/recognised_message.dart';
import '../providers/translate_providers.dart';
import '../widgets/translate_widgets.dart';

/// 31 Review and Speak: check and fix the recognised text before it is
/// spoken aloud. Opened from Live Translation (15) with the message.
class ReviewSpeakScreen extends ConsumerStatefulWidget {
  const ReviewSpeakScreen({super.key, this.message});

  final RecognisedMessage? message;

  @override
  ConsumerState<ReviewSpeakScreen> createState() => _ReviewSpeakScreenState();
}

class _ReviewSpeakScreenState extends ConsumerState<ReviewSpeakScreen> {
  late final TextEditingController _text;
  late List<RecognisedWord> _words;
  bool _speaking = false;

  final List<String> _phrases = [
    'I need help',
    "I can't hear, please type",
    'Take me to a doctor',
    'Thank you',
  ];

  static const _phraseColors = [
    AppColors.roleDeaf,
    AppColors.roleMute,
    AppColors.phrasePurple,
    AppColors.phraseGreen,
  ];

  @override
  void initState() {
    super.initState();
    _words = List.of(widget.message?.words ?? const []);
    _text = TextEditingController(text: RecognisedMessage(_words).sentence)
      ..addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  /// Keeps the word chips in step with what the user typed. A word keeps
  /// its confidence while it is unchanged; edited words count as checked.
  void _onTextChanged() {
    final typed = _text.text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final updated = <RecognisedWord>[];
    var i = 0;
    for (final w in typed) {
      final old = i < _words.length ? _words[i] : null;
      updated.add(
        old != null && old.text.toLowerCase() == w.toLowerCase()
            ? old
            : RecognisedWord(text: w.toUpperCase()),
      );
      i++;
    }
    setState(() => _words = updated);
  }

  void _setText(String text) {
    _text.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _replaceWord(int index, String word) {
    final parts = _text.text.split(RegExp(r'\s+'))
      ..removeWhere((w) => w.isEmpty);
    if (index >= parts.length) return;
    parts[index] = index == 0
        ? word[0].toUpperCase() + word.substring(1).toLowerCase()
        : (word == 'I' ? word : word.toLowerCase());
    _setText(parts.join(' '));
  }

  Future<void> _fixWord(int index) async {
    final word = _words[index];
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.cream,
      showDragHandle: true,
      builder: (context) => _FixWordSheet(word: word),
    );
    if (!mounted || picked == null || picked.trim().isEmpty) return;
    if (picked.trim().toLowerCase() == word.text.toLowerCase()) {
      // The user checked the word and kept it: it is no longer unclear.
      setState(() => _words[index] = word.copyWith(confidence: 1));
    } else {
      _replaceWord(index, picked.trim());
    }
  }

  Future<void> _speak() async {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    setState(() => _speaking = true);
    await ref.read(textToSpeechProvider).speak(text);
    if (mounted) setState(() => _speaking = false);
  }

  void _copy() {
    if (_text.text.trim().isEmpty) return;
    Clipboard.setData(ClipboardData(text: _text.text.trim()));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Text copied')));
  }

  Future<void> _addPhrase() async {
    final phrase = await showDialog<String>(
      context: context,
      builder: (context) => const _AddPhraseDialog(),
    );
    if (phrase != null && phrase.trim().isNotEmpty) {
      setState(() => _phrases.add(phrase.trim()));
    }
  }

  @override
  Widget build(BuildContext context) {
    const look = TranslateLook.outfit;
    final hasUnclear = _words.any((w) => w.isUnclear);
    return KsScreen(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TranslateHeader(
            section: 'REVIEW BEFORE SPEAKING',
            look: look,
            showLogo: false,
            onSkip: () => context.go(AppRoutes.dashboard),
          ),
          const SizedBox(height: 24),
          Text(
            'Check your message',
            textAlign: TextAlign.center,
            style: AppText.outfit(
              25,
              weight: FontWeight.w700,
              color: AppColors.brownDeep,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Fix any word before it is spoken',
            textAlign: TextAlign.center,
            style: AppText.courier(14),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: TranslatePanel(
              title: 'Recognised from your signs',
              look: look,
              radius: 22,
              titlePadding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                child: Column(
                  children: [
                    _MessageField(controller: _text),
                    const SizedBox(height: 16),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (var i = 0; i < _words.length; i++) _wordChip(i),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      hasUnclear
                          ? 'Highlighted word was unclear. Tap it to change.'
                          : 'Tap a word to change it.',
                      textAlign: TextAlign.center,
                      style: AppText.outfit(11, color: AppColors.mutedOutfit),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Row(
              children: [
                Expanded(
                  child: KsButton(
                    label: _speaking ? 'Speaking…' : 'Speak',
                    onPressed: _speaking ? null : _speak,
                    color: AppColors.terracotta,
                    height: 55,
                    radius: 28,
                    leading: const Icon(
                      Icons.volume_up_outlined,
                      size: 18,
                      color: AppColors.brownDeep,
                    ),
                    textStyle: AppText.outfit(
                      18,
                      weight: FontWeight.w700,
                      color: AppColors.brownDeep,
                    ),
                  ),
                ),
                const SizedBox(width: 11),
                Material(
                  color: Colors.white,
                  shape: const CircleBorder(
                    side: BorderSide(color: AppColors.cardBorder),
                  ),
                  child: IconButton(
                    tooltip: 'Copy text',
                    onPressed: _copy,
                    constraints: const BoxConstraints.tightFor(
                      width: 53,
                      height: 53,
                    ),
                    icon: const Icon(
                      Icons.copy_outlined,
                      size: 18,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 29),
            child: Semantics(
              header: true,
              child: Text(
                'Quick Phrases',
                style: AppText.outfit(
                  19,
                  weight: FontWeight.w700,
                  color: AppColors.brownDeep,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            // Two tiles per row; each row is as tall as its taller tile.
            child: Column(
              children: [
                for (var row = 0; row < _phrases.length; row += 2)
                  Padding(
                    padding: EdgeInsets.only(top: row == 0 ? 0 : 10),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = row; i < row + 2; i++) ...[
                            if (i > row) const SizedBox(width: 11),
                            Expanded(
                              child: i < _phrases.length
                                  ? _PhraseTile(
                                      label: _phrases[i],
                                      color:
                                          _phraseColors[i %
                                              _phraseColors.length],
                                      onTap: () => _setText(_phrases[i]),
                                    )
                                  : const SizedBox(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 29),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Semantics(
                button: true,
                child: InkWell(
                  onTap: _addPhrase,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      '+ Add your own phrase',
                      style: AppText.outfit(
                        14.5,
                        weight: FontWeight.w700,
                        color: AppColors.badgeText,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _wordChip(int i) {
    final w = _words[i];
    final percent = (w.confidence * 100).round();
    return WordChip(
      label: w.isUnclear
          ? '${w.text.toUpperCase()} · $percent%'
          : w.text.toUpperCase(),
      highlighted: w.isUnclear,
      height: 26,
      fontSize: 13,
      onTap: () => _fixWord(i),
      semanticLabel: w.isUnclear
          ? 'Unclear word ${w.text}, $percent percent sure. Tap to change.'
          : 'Change ${w.text}',
    );
  }
}

class _MessageField extends StatelessWidget {
  const _MessageField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.fieldBorderAccent),
    );
    return TextField(
      controller: controller,
      minLines: 2,
      maxLines: 4,
      textAlign: TextAlign.center,
      textCapitalization: TextCapitalization.sentences,
      style: AppText.outfit(
        21,
        weight: FontWeight.w600,
        color: AppColors.brownDeep,
        height: 1.3,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.softFieldFill,
        hintText: 'Type your message',
        hintStyle: AppText.outfit(18, color: AppColors.muted),
        contentPadding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: AppColors.terracotta, width: 1.5),
        ),
      ),
    );
  }
}

class _PhraseTile extends StatelessWidget {
  const _PhraseTile({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      hint: 'Puts this phrase in the message',
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 66),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  label,
                  style: AppText.outfit(
                    15.5,
                    weight: FontWeight.w700,
                    color: AppColors.brownDeep,
                    height: 1.3,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet to change one word: the AI's other guesses, or type it.
class _FixWordSheet extends StatefulWidget {
  const _FixWordSheet({required this.word});

  final RecognisedWord word;

  @override
  State<_FixWordSheet> createState() => _FixWordSheetState();
}

class _FixWordSheetState extends State<_FixWordSheet> {
  final _typed = TextEditingController();

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final options = {...widget.word.alternatives}
        .where((w) => w.toLowerCase() != widget.word.text.toLowerCase());
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Change "${widget.word.text.toUpperCase()}"',
            style: AppText.outfit(
              20,
              weight: FontWeight.w600,
              color: AppColors.brownDeep,
            ),
          ),
          if (options.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'Did you mean?',
              style: AppText.outfit(13, color: AppColors.mutedOutfit),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                for (final w in options)
                  WordChip(
                    label: w,
                    onTap: () => Navigator.pop(context, w),
                    semanticLabel: 'Use $w',
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _typed,
            autofocus: options.isEmpty,
            textInputAction: TextInputAction.done,
            onSubmitted: (v) => Navigator.pop(context, v),
            style: AppText.outfit(16, color: AppColors.ink),
            decoration: InputDecoration(
              hintText: 'Or type the word',
              filled: true,
              fillColor: AppColors.inputFill,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.inputBorder),
              ),
              suffixIcon: IconButton(
                tooltip: 'Use typed word',
                onPressed: () => Navigator.pop(context, _typed.text),
                icon: const Icon(Icons.check, color: AppColors.terracotta),
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.pop(context, widget.word.text),
            child: Text(
              'Keep "${widget.word.text.toUpperCase()}"',
              style: AppText.outfit(
                14,
                weight: FontWeight.w600,
                color: AppColors.badgeText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddPhraseDialog extends StatefulWidget {
  const _AddPhraseDialog();

  @override
  State<_AddPhraseDialog> createState() => _AddPhraseDialogState();
}

class _AddPhraseDialogState extends State<_AddPhraseDialog> {
  final _phrase = TextEditingController();

  @override
  void dispose() {
    _phrase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cream,
      title: Text(
        'Add your own phrase',
        style: AppText.outfit(
          20,
          weight: FontWeight.w600,
          color: AppColors.brownDeep,
        ),
      ),
      content: TextField(
        controller: _phrase,
        autofocus: true,
        maxLength: 60,
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: (v) => Navigator.pop(context, v),
        decoration: const InputDecoration(
          hintText: 'e.g. Please call my mother',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.terracotta),
          onPressed: () => Navigator.pop(context, _phrase.text),
          child: const Text('Add'),
        ),
      ],
    );
  }
}
