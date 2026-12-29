import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_settings.dart';

/// Reads and writes [AppSettings] in shared_preferences.
class AppSettingsStore {
  const AppSettingsStore(this.prefs);

  final SharedPreferences prefs;

  static const _p = 'settings.';

  static T _enum<T extends Enum>(List<T> values, String? name, T fallback) =>
      values.where((v) => v.name == name).firstOrNull ?? fallback;

  AppSettings load() {
    const d = AppSettings();
    return AppSettings(
      language: _enum(
        AppLanguage.values,
        prefs.getString('${_p}language'),
        d.language,
      ),
      signLanguage: _enum(
        SignLanguage.values,
        prefs.getString('${_p}signLanguage'),
        d.signLanguage,
      ),
      textScale: (prefs.getDouble('${_p}textScale') ?? d.textScale).clamp(
        AppSettings.minScale,
        AppSettings.maxScale,
      ),
      highContrast: prefs.getBool('${_p}highContrast') ?? d.highContrast,
      darkMode: _enum(
        DarkMode.values,
        prefs.getString('${_p}darkMode'),
        d.darkMode,
      ),
      vibration: prefs.getBool('${_p}vibration') ?? d.vibration,
      flash: prefs.getBool('${_p}flash') ?? d.flash,
      reviewBeforeSpeaking:
          prefs.getBool('${_p}reviewBeforeSpeaking') ?? d.reviewBeforeSpeaking,
    );
  }

  Future<void> save(AppSettings s) async {
    await prefs.setString('${_p}language', s.language.name);
    await prefs.setString('${_p}signLanguage', s.signLanguage.name);
    await prefs.setDouble('${_p}textScale', s.textScale);
    await prefs.setBool('${_p}highContrast', s.highContrast);
    await prefs.setString('${_p}darkMode', s.darkMode.name);
    await prefs.setBool('${_p}vibration', s.vibration);
    await prefs.setBool('${_p}flash', s.flash);
    await prefs.setBool('${_p}reviewBeforeSpeaking', s.reviewBeforeSpeaking);
  }
}
