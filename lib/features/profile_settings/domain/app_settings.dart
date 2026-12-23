import 'package:flutter/material.dart';

enum AppLanguage {
  english('English'),
  urdu('اردو Urdu');

  const AppLanguage(this.label);
  final String label;
}

enum SignLanguage {
  psl('PSL', 'Pakistan Sign Language'),
  asl('ASL', 'American Sign Language');

  const SignLanguage(this.short, this.label);
  final String short;
  final String label;
}

enum DarkMode {
  off('Off', ThemeMode.light),
  on('On', ThemeMode.dark),
  system('System', ThemeMode.system);

  const DarkMode(this.label, this.themeMode);
  final String label;
  final ThemeMode themeMode;
}

/// 12 App Settings. Saved with shared_preferences and loaded at app start.
class AppSettings {
  const AppSettings({
    this.language = AppLanguage.english,
    this.signLanguage = SignLanguage.psl,
    this.textScale = 1.0,
    this.highContrast = false,
    this.darkMode = DarkMode.off,
    this.vibration = true,
    this.flash = false,
    this.reviewBeforeSpeaking = true,
  });

  static const double minScale = 0.9;
  static const double maxScale = 1.5;

  /// TODO(i18n): translate the app's strings; only the choice is saved now.
  final AppLanguage language;

  /// TODO(signs): switch lesson videos and the sign model when ASL content
  /// exists. The app uses PSL.
  final SignLanguage signLanguage;

  /// 0.9 to 1.5, multiplies the phone's own text size, app-wide.
  final double textScale;
  final bool highContrast;
  final DarkMode darkMode;

  /// TODO(alerts): used for guardian notifications. SOS always vibrates so
  /// its status is never shown by text alone.
  final bool vibration;

  /// TODO(alerts): flash the camera light on alerts (needs a torch plugin).
  final bool flash;

  /// Flow 2: "Translate to Speech" opens 31 Review & Speak first. Off =
  /// speak straight away.
  final bool reviewBeforeSpeaking;

  AppSettings copyWith({
    AppLanguage? language,
    SignLanguage? signLanguage,
    double? textScale,
    bool? highContrast,
    DarkMode? darkMode,
    bool? vibration,
    bool? flash,
    bool? reviewBeforeSpeaking,
  }) => AppSettings(
    language: language ?? this.language,
    signLanguage: signLanguage ?? this.signLanguage,
    textScale: textScale ?? this.textScale,
    highContrast: highContrast ?? this.highContrast,
    darkMode: darkMode ?? this.darkMode,
    vibration: vibration ?? this.vibration,
    flash: flash ?? this.flash,
    reviewBeforeSpeaking: reviewBeforeSpeaking ?? this.reviewBeforeSpeaking,
  );
}
