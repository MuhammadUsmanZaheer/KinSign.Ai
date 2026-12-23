import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/app_settings.dart';
import '../providers/profile_providers.dart';
import '../widgets/profile_widgets.dart';

/// 12 App Settings. Edits stay on this screen until "Save App Settings";
/// then they apply app-wide and are saved on the phone (shared_preferences).
class AppSettingsScreen extends ConsumerStatefulWidget {
  const AppSettingsScreen({super.key});

  @override
  ConsumerState<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends ConsumerState<AppSettingsScreen> {
  late AppSettings _s = ref.read(appSettingsProvider);

  void _set(AppSettings s) => setState(() => _s = s);

  Future<void> _save() async {
    await ref.read(appSettingsProvider.notifier).save(_s);
    if (!mounted) return;
    showProfileMessage(context, 'Saved');
    profileBack(context);
  }

  @override
  Widget build(BuildContext context) {
    final percent = (_s.textScale * 100).round();
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Column(
          children: [
            const BackTitle(title: 'App Settings'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(21, 22, 21, 24),
                children: [
                  const SectionHeading(
                    title: 'Make KinSign feel like you.',
                    subtitle: 'Manage your everyday app preferences.',
                  ),
                  const SizedBox(height: 18),
                  _Group(
                    title: 'Language',
                    children: [
                      _Choice<AppLanguage>(
                        label: 'App language',
                        values: AppLanguage.values,
                        selected: _s.language,
                        text: (v) => v.label,
                        onSelected: (v) => _set(_s.copyWith(language: v)),
                      ),
                      _Choice<SignLanguage>(
                        label: 'Sign language',
                        values: SignLanguage.values,
                        selected: _s.signLanguage,
                        text: (v) => v.short,
                        semantic: (v) => v.label,
                        onSelected: (v) => _set(_s.copyWith(signLanguage: v)),
                      ),
                    ],
                  ),
                  _Group(
                    title: 'Display',
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Text size',
                                style: pInter(13.5, weight: FontWeight.w500),
                              ),
                            ),
                            Text(
                              '$percent%',
                              style: pInter(
                                13.5,
                                weight: FontWeight.w600,
                                color: AppColors.editText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: AppColors.terracotta,
                          inactiveTrackColor: AppColors.editBg,
                          thumbColor: AppColors.terracotta,
                          overlayColor: AppColors.terracotta.withAlpha(30),
                        ),
                        child: Slider(
                          value: _s.textScale,
                          min: AppSettings.minScale,
                          max: AppSettings.maxScale,
                          divisions: 12,
                          label: '$percent%',
                          semanticFormatterCallback: (v) =>
                              '${(v * 100).round()}%',
                          onChanged: (v) => _set(_s.copyWith(textScale: v)),
                        ),
                      ),
                      // Live preview at the chosen size.
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.editBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Builder(
                          builder: (context) {
                            final base = MediaQuery.textScalerOf(context);
                            final current = ref.watch(appSettingsProvider);
                            return MediaQuery(
                              data: MediaQuery.of(context).copyWith(
                                textScaler: TextScaler.linear(
                                  base.scale(1) /
                                      current.textScale *
                                      _s.textScale,
                                ),
                              ),
                              child: Text(
                                'Preview: Assalam-o-Alaikum! This is how '
                                'text will look.',
                                style: pInter(13.5),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 6),
                      SwitchRow(
                        label: 'High contrast',
                        subtitle: 'Stronger colours, easier to read',
                        value: _s.highContrast,
                        onChanged: (v) => _set(_s.copyWith(highContrast: v)),
                      ),
                      _Choice<DarkMode>(
                        label: 'Dark mode',
                        values: DarkMode.values,
                        selected: _s.darkMode,
                        text: (v) => v.label,
                        onSelected: (v) => _set(_s.copyWith(darkMode: v)),
                      ),
                    ],
                  ),
                  _Group(
                    title: 'Alerts',
                    children: [
                      SwitchRow(
                        label: 'Vibration alerts',
                        subtitle: 'SOS always vibrates',
                        value: _s.vibration,
                        onChanged: (v) => _set(_s.copyWith(vibration: v)),
                      ),
                      SwitchRow(
                        label: 'Flash alerts',
                        subtitle: 'Blink the camera light',
                        value: _s.flash,
                        onChanged: (v) => _set(_s.copyWith(flash: v)),
                      ),
                    ],
                  ),
                  _Group(
                    title: 'Translation',
                    children: [
                      SwitchRow(
                        label: 'Review text before speaking',
                        subtitle: 'Check the sentence before it is spoken',
                        value: _s.reviewBeforeSpeaking,
                        onChanged: (v) =>
                            _set(_s.copyWith(reviewBeforeSpeaking: v)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Changes apply when you save.',
                    textAlign: TextAlign.center,
                    style: pInter(12, color: AppColors.mutedInter),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 53,
                    child: FilledButton(
                      onPressed: _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.terracotta,
                        foregroundColor: AppColors.brownDeep,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: Text(
                        'Save App Settings',
                        style: pInter(15.5, weight: FontWeight.w600),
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

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: ProfileCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                title.toUpperCase(),
                style: pInter(
                  11,
                  weight: FontWeight.w600,
                  color: AppColors.mutedInter,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Label and a row of pill buttons (one selected).
class _Choice<T> extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.values,
    required this.selected,
    required this.text,
    required this.onSelected,
    this.semantic,
  });

  final String label;
  final List<T> values;
  final T selected;
  final String Function(T) text;
  final String Function(T)? semantic;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: pInter(13.5, weight: FontWeight.w500)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final v in values)
                Semantics(
                  container: true,
                  button: true,
                  selected: v == selected,
                  label: '$label: ${(semantic ?? text)(v)}',
                  excludeSemantics: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => onSelected(v),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 40),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: v == selected
                            ? AppColors.terracotta
                            : AppColors.editBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        text(v),
                        style: pInter(
                          13,
                          weight: FontWeight.w600,
                          color: v == selected
                              ? AppColors.brownDeep
                              : AppColors.editText,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
