import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../learning/presentation/providers/learning_providers.dart';
import '../../data/app_settings_store.dart';
import '../../domain/app_settings.dart';
import '../../domain/learning_summary.dart';

/// Set in main() once SharedPreferences has loaded. Null (tests) = settings
/// live in memory only.
final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);

final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettings>(
  AppSettingsNotifier.new,
);

class AppSettingsNotifier extends Notifier<AppSettings> {
  AppSettingsStore? get _store {
    final prefs = ref.read(sharedPreferencesProvider);
    return prefs == null ? null : AppSettingsStore(prefs);
  }

  @override
  AppSettings build() => _store?.load() ?? const AppSettings();

  Future<void> save(AppSettings settings) async {
    state = settings;
    await _store?.save(settings);
  }
}

/// "Now", so tests can fix the date (streak).
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Stats for 09 Profile and 10 Learning History, from the Flow 3 data.
final learningSummaryProvider = Provider<LearningSummary>(
  (ref) => LearningSummary(
    courses: ref.watch(coursesProvider),
    progress: ref.watch(learningProgressProvider),
    badgeCount: ref.watch(badgesProvider).length,
    now: ref.watch(clockProvider)(),
  ),
);

/// Picks a profile photo with image_picker. Returns the file path, or null.
final photoPickerProvider = Provider<Future<String?> Function(ImageSource)>(
  (ref) => (source) async {
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 800,
      imageQuality: 85,
    );
    return file?.path;
  },
);

/// Opens a tel: or mailto: link in the dialer / email app.
final linkLauncherProvider = Provider<Future<bool> Function(Uri)>(
  (ref) => launchUrl,
);

/// Shares a PDF through the system share sheet (printing package).
final pdfSharerProvider =
    Provider<Future<void> Function(Uint8List bytes, String filename)>(
      (ref) => (bytes, filename) async {
        await Printing.sharePdf(bytes: bytes, filename: filename);
      },
    );
