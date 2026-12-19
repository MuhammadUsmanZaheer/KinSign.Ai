import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Font families bundled in assets/fonts (see pubspec.yaml).
abstract final class AppFonts {
  static const String nunito = 'Nunito';
  static const String inter = 'Inter';
  static const String outfit = 'Outfit';
  static const String robotoMono = 'RobotoMono';
  static const String courier = 'CourierPrime';
}

/// Text style helpers. The designs mix three fonts, so each screen picks the
/// helper matching its design.
abstract final class AppText {
  static TextStyle nunito(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.brown,
    double? height,
    double? letterSpacing,
    TextDecoration? decoration,
  }) => _style(
    AppFonts.nunito,
    size,
    weight,
    color,
    height,
    letterSpacing,
    decoration,
  );

  static TextStyle inter(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.brownInter,
    double? height,
    double? letterSpacing,
    TextDecoration? decoration,
  }) => _style(
    AppFonts.inter,
    size,
    weight,
    color,
    height,
    letterSpacing,
    decoration,
  );

  static TextStyle outfit(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.ink,
    double? height,
    double? letterSpacing,
    TextDecoration? decoration,
  }) => _style(
    AppFonts.outfit,
    size,
    weight,
    color,
    height,
    letterSpacing,
    decoration,
  );

  /// Monospace labels on the Live Translation and Text to Sign designs.
  static TextStyle robotoMono(
    double size, {
    FontWeight weight = FontWeight.w500,
    Color color = AppColors.slate,
    double? height,
    double? letterSpacing,
  }) => _style(
    AppFonts.robotoMono,
    size,
    weight,
    color,
    height,
    letterSpacing,
    null,
  );

  /// Typewriter labels on the Sign Again, Review and Face-to-Face designs.
  static TextStyle courier(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.slate,
    double? height,
    double? letterSpacing,
  }) => _style(
    AppFonts.courier,
    size,
    weight,
    color,
    height,
    letterSpacing,
    null,
  );

  static TextStyle _style(
    String family,
    double size,
    FontWeight weight,
    Color color,
    double? height,
    double? letterSpacing,
    TextDecoration? decoration,
  ) => TextStyle(
    fontFamily: family,
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
    decoration: decoration,
    decorationColor: color,
  );
}
