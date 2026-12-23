import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/profile_settings/domain/app_settings.dart';
import 'features/profile_settings/presentation/providers/profile_providers.dart';

/// Root widget of KinSign AI.
class KinSignApp extends ConsumerWidget {
  const KinSignApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final settings = ref.watch(appSettingsProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
      builder: (context, child) =>
          AppDisplay(settings: settings, child: child ?? const SizedBox()),
    );
  }
}

/// Applies the 12 App Settings display choices to every screen: text size
/// (through MediaQuery's textScaler), high contrast and dark mode.
///
/// The screens use the exact colours of the designs, so dark mode and high
/// contrast are colour filters over the whole app instead of a second theme:
/// dark mode inverts brightness but keeps the hues (like "smart invert").
class AppDisplay extends StatelessWidget {
  const AppDisplay({super.key, required this.settings, required this.child});

  final AppSettings settings;
  final Widget child;

  static const List<double> _darkMatrix = [
    0.574, -1.430, -0.144, 0, 255, //
    -0.426, -0.430, -0.144, 0, 255, //
    -0.426, -1.430, 0.856, 0, 255, //
    0, 0, 0, 1, 0,
  ];

  static const double _contrast = 1.35;
  static const double _offset = (1 - _contrast) * 128;
  static const List<double> _contrastMatrix = [
    _contrast, 0, 0, 0, _offset, //
    0, _contrast, 0, 0, _offset, //
    0, 0, _contrast, 0, _offset, //
    0, 0, 0, 1, 0,
  ];

  static bool isDark(DarkMode mode, Brightness platform) => switch (mode) {
    DarkMode.on => true,
    DarkMode.off => false,
    DarkMode.system => platform == Brightness.dark,
  };

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final systemScale = media.textScaler.scale(10) / 10;
    final Widget scaled = MediaQuery(
      data: media.copyWith(
        textScaler: TextScaler.linear(systemScale * settings.textScale),
        highContrast: settings.highContrast || media.highContrast,
      ),
      child: child,
    );
    var out = scaled;
    if (settings.highContrast) {
      out = ColorFiltered(
        colorFilter: const ColorFilter.matrix(_contrastMatrix),
        child: out,
      );
    }
    if (isDark(settings.darkMode, media.platformBrightness)) {
      out = ColorFiltered(
        colorFilter: const ColorFilter.matrix(_darkMatrix),
        child: out,
      );
    }
    return out;
  }
}
