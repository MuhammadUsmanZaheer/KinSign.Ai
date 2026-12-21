import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/link_text.dart';

/// The two type styles the translate designs use: Nunito + Roboto Mono
/// (screens 15 and 22) or Outfit + Courier (screens 29, 31 and 30).
enum TranslateLook { nunito, outfit }

extension TranslateLookStyles on TranslateLook {
  bool get isOutfit => this == TranslateLook.outfit;

  TextStyle sans(
    double size, {
    FontWeight weight = FontWeight.w700,
    Color color = AppColors.brown,
    double? height,
  }) => isOutfit
      ? AppText.outfit(size, weight: weight, color: color, height: height)
      : AppText.nunito(size, weight: weight, color: color, height: height);

  TextStyle mono(
    double size, {
    FontWeight weight = FontWeight.w500,
    Color color = AppColors.slate,
    double? height,
    double? letterSpacing,
  }) => isOutfit
      ? AppText.courier(
          size,
          weight: weight == FontWeight.w500 ? FontWeight.w400 : weight,
          color: color,
          height: height,
          letterSpacing: letterSpacing,
        )
      : AppText.robotoMono(
          size,
          weight: weight,
          color: color,
          height: height,
          letterSpacing: letterSpacing,
        );
}

/// "skip / KinSign AI / · SECTION NAME" header at the top of the translate
/// screens, with the hands logo on the right.
class TranslateHeader extends StatelessWidget {
  const TranslateHeader({
    super.key,
    required this.section,
    this.onSkip,
    this.look = TranslateLook.nunito,
    this.showLogo = true,
    this.sectionIndent = 0,
    this.sectionTrailing,
  });

  /// e.g. "REAL-TIME TRANSLATION."
  final String section;

  /// Shows the "skip" link when set.
  final VoidCallback? onSkip;
  final TranslateLook look;
  final bool showLogo;
  final double sectionIndent;
  final Widget? sectionTrailing;

  @override
  Widget build(BuildContext context) {
    final outfit = look.isOutfit;
    return Padding(
      padding: EdgeInsets.fromLTRB(outfit ? 20 : 13, outfit ? 24 : 14, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (onSkip != null)
                      TextLink(
                        label: 'skip',
                        onTap: onSkip!,
                        style: look.sans(
                          outfit ? 13 : 15,
                          weight: outfit ? FontWeight.w600 : FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    Padding(
                      padding: EdgeInsets.only(left: outfit ? 26 : 28),
                      child: Text(
                        AppConstants.appName,
                        style: look.sans(
                          outfit ? 27 : 26,
                          weight: outfit ? FontWeight.w600 : FontWeight.w700,
                          height: 1.15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (showLogo)
                ExcludeSemantics(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Image.asset(AppAssets.translateHands, width: 33),
                  ),
                ),
            ],
          ),
          SizedBox(height: outfit ? 12 : 8),
          Padding(
            padding: EdgeInsets.only(left: sectionIndent),
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    '· $section',
                    style: look.mono(
                      outfit ? 14 : 14,
                      letterSpacing: outfit ? 0.4 : 0.6,
                    ),
                  ),
                ),
                ?sectionTrailing,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Card with a brown title strip and a white body, used for results.
class TranslatePanel extends StatelessWidget {
  const TranslatePanel({
    super.key,
    required this.title,
    required this.child,
    this.look = TranslateLook.nunito,
    this.radius = 25,
    this.titlePadding = const EdgeInsets.fromLTRB(16, 18, 16, 14),
  });

  final String title;
  final Widget child;
  final TranslateLook look;
  final double radius;
  final EdgeInsets titlePadding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.panelHeader,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: titlePadding,
            child: Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: look.mono(
                  15,
                  weight: FontWeight.w700,
                  color: Colors.white,
                  height: look.isOutfit ? 1.25 : 2.2,
                ),
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.fieldFill,
              borderRadius: BorderRadius.circular(radius),
            ),
            child: child,
          ),
        ],
      ),
    );
  }
}

/// Grey box where the camera preview will go.
///
/// TODO(camera): show the `camera` package's CameraPreview here and feed its
/// frames to the TFLite sign model (see SignRecognizer).
class CameraBox extends StatelessWidget {
  const CameraBox({
    super.key,
    required this.isOn,
    this.height = 234,
    this.radius = 20,
    this.iconSize = 70,
    this.iconColor = AppColors.cameraIcon,
    this.overlay,
    this.onTap,
    this.showStatus = true,
  });

  final bool isOn;
  final double height;
  final double radius;
  final double iconSize;
  final Color iconColor;

  /// Drawn over the preview, e.g. the hand guide on "Sign again".
  final Widget? overlay;

  /// Turns the camera on or off.
  final VoidCallback? onTap;

  /// Shows the "Camera on" pill.
  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: isOn ? 'Camera preview, camera on' : 'Camera preview, camera off',
      button: onTap != null,
      hint: onTap == null
          ? null
          : (isOn ? 'Turn camera off' : 'Turn camera on'),
      excludeSemantics: true,
      child: Material(
        color: AppColors.cameraBg,
        borderRadius: BorderRadius.circular(radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: Stack(
              children: [
                Center(
                  child: Icon(
                    Icons.photo_camera_outlined,
                    size: iconSize,
                    color: iconColor,
                  ),
                ),
                ?overlay,
                if (showStatus)
                  Positioned(
                    left: 10,
                    top: 10,
                    child: CameraStatusChip(isOn: isOn),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// White "● Camera on" pill.
class CameraStatusChip extends StatelessWidget {
  const CameraStatusChip({super.key, required this.isOn});

  final bool isOn;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(9, 5, 10, 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: isOn ? AppColors.liveDot : AppColors.muted,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 7),
            Text(
              isOn ? 'Camera on' : 'Camera off',
              style: AppText.outfit(
                12,
                weight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Rounded word chip ("HELP", "WATER · 61%").
class WordChip extends StatelessWidget {
  const WordChip({
    super.key,
    required this.label,
    this.onTap,
    this.highlighted = false,
    this.height = 40,
    this.fontSize = 14,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onTap;
  final bool highlighted;
  final double height;
  final double fontSize;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(height / 2);
    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: Material(
        color: highlighted ? AppColors.iconCameraBg : AppColors.chipBg,
        shape: RoundedRectangleBorder(
          borderRadius: height >= 34 ? radius : BorderRadius.circular(8),
          side: highlighted
              ? BorderSide.none
              : const BorderSide(color: AppColors.chipBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: height >= 34 ? 20 : 10,
                vertical: 4,
              ),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: AppText.outfit(
                    fontSize,
                    weight: highlighted ? FontWeight.w700 : FontWeight.w600,
                    color: highlighted ? AppColors.badgeText : AppColors.ink,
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
