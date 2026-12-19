import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text.dart';

/// App-wide Material theme. Individual screens style their own text to match
/// the designs; this theme covers defaults such as background and inputs.
abstract final class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    fontFamily: AppFonts.inter,
    scaffoldBackgroundColor: AppColors.cream,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.terracotta,
      primary: AppColors.terracotta,
      surface: AppColors.cream,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.brownInter,
      selectionHandleColor: AppColors.terracotta,
    ),
  );
}
