import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../domain/learning_models.dart';

/// Card colour of each course on E-Learning Modules (14).
Color courseColor(int index) => const [
  AppColors.courseAlphabet,
  AppColors.courseBlue,
  AppColors.masteryGreen,
][index % 3];

/// Card colour of each course on Progress (19).
Color masteryColor(int index) => const [
  AppColors.masteryBg,
  AppColors.masteryGreen,
  AppColors.courseBlue,
][index % 3];

/// Back arrow + title row used at the top of the learning screens.
class LearnTopBar extends StatelessWidget {
  const LearnTopBar({
    super.key,
    required this.title,
    required this.style,
    this.trailing,
    this.onBack,
    this.iconColor = AppColors.brownInter,
  });

  final String title;
  final TextStyle style;
  final Widget? trailing;
  final VoidCallback? onBack;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Back',
          onPressed: onBack ?? () => Navigator.of(context).maybePop(),
          icon: Icon(Icons.arrow_back, color: iconColor),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: style,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Bookmark toggle (kept in the widget only for now).
class BookmarkButton extends StatefulWidget {
  const BookmarkButton({super.key, this.color = AppColors.brownInter});

  final Color color;

  @override
  State<BookmarkButton> createState() => _BookmarkButtonState();
}

class _BookmarkButtonState extends State<BookmarkButton> {
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: _saved ? 'Remove bookmark' : 'Bookmark',
      isSelected: _saved,
      onPressed: () => setState(() => _saved = !_saved),
      icon: Icon(
        _saved ? Icons.bookmark : Icons.bookmark_border,
        color: widget.color,
      ),
    );
  }
}

/// Spaced capitals label ("KINSIGN AI", "PSL ALPHABET & NUMBERS").
class SpacedLabel extends StatelessWidget {
  const SpacedLabel(
    this.text, {
    super.key,
    this.size = 11.5,
    this.color = AppColors.rust,
    this.spacing = 2.4,
    this.outfit = false,
  });

  final String text;
  final double size;
  final Color color;
  final double spacing;
  final bool outfit;

  @override
  Widget build(BuildContext context) {
    final style = outfit
        ? AppText.outfit(size, weight: FontWeight.w600, color: color)
        : AppText.inter(size, weight: FontWeight.w600, color: color);
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style.copyWith(letterSpacing: spacing),
    );
  }
}

/// Circular progress ring with something in the middle.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.size,
    required this.color,
    this.track = AppColors.toggleOff,
    this.stroke = 7,
    this.child,
  });

  final double value;
  final double size;
  final Color color;
  final Color track;
  final double stroke;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _RingPainter(value.clamp(0, 1), color, track, stroke),
        child: Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.color, this.track, this.stroke);

  final double value;
  final Color color;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(r, 0, math.pi * 2, false, paint..color = track);
    if (value > 0) {
      canvas.drawArc(
        r,
        -math.pi / 2,
        math.pi * 2 * value,
        false,
        paint..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color;
}

/// Rounded filled button with the label centred and an arrow on the right.
class ArrowButton extends StatelessWidget {
  const ArrowButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.color,
    required this.textStyle,
    this.height = 40,
    this.radius = 14,
    this.arrowColor = Colors.white,
    this.centered = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final TextStyle textStyle;
  final double height;
  final double radius;
  final Color arrowColor;

  /// Centre the label (true) or put it on the left (false).
  final bool centered;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      excludeSemantics: true,
      child: Opacity(
        opacity: onPressed == null ? 0.5 : 1,
        child: Material(
          color: color,
          borderRadius: BorderRadius.circular(radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: height),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    if (centered) const SizedBox(width: 24),
                    Expanded(
                      child: Text(
                        label,
                        textAlign: centered
                            ? TextAlign.center
                            : TextAlign.start,
                        style: textStyle,
                      ),
                    ),
                    Icon(Icons.arrow_forward, size: 20, color: arrowColor),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two tilted tiles drawn on each course card (the "A 1" art on 14).
class CourseArt extends StatelessWidget {
  const CourseArt({super.key, required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final (Widget front, Widget back) = switch (index % 3) {
      0 => (
        _tileText('A', AppColors.rust, 46),
        _tileText('1', AppColors.brownInter, 40),
      ),
      1 => (
        _tileText('Hi', AppColors.rust, 36),
        const Icon(
          Icons.waving_hand_outlined,
          size: 34,
          color: AppColors.brownInter,
        ),
      ),
      _ => (
        const Icon(Icons.family_restroom, size: 40, color: AppColors.rust),
        const Icon(
          Icons.health_and_safety_outlined,
          size: 34,
          color: AppColors.brownInter,
        ),
      ),
    };
    return ExcludeSemantics(
      child: SizedBox(
        width: 165,
        height: 98,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              child: Transform.rotate(
                angle: -0.14,
                child: _tile(AppColors.fieldFill, 72, 80, front),
              ),
            ),
            Positioned(
              left: 58,
              top: 22,
              child: Transform.rotate(
                angle: 0.14,
                child: _tile(AppColors.apricot, 64, 70, back),
              ),
            ),
            Positioned(
              left: 139,
              top: 12,
              child: Text(
                '*',
                style: AppText.inter(
                  40,
                  weight: FontWeight.w500,
                  color: AppColors.rust,
                  height: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _tile(Color color, double w, double h, Widget child) =>
      Container(
        width: w,
        height: h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
        ),
        child: child,
      );

  static Widget _tileText(String t, Color c, double size) => Text(
    t,
    style: AppText.inter(size, weight: FontWeight.w800, color: c, height: 1),
  );
}

/// The badge picture: "Aa", trophy, footsteps or flame.
Widget badgeSymbol(BadgeArt art, {required double size, required Color color}) {
  return switch (art) {
    BadgeArt.letters => Text(
      'Aa',
      style: AppText.inter(
        size,
        weight: FontWeight.w700,
        color: color,
        height: 1,
      ),
    ),
    BadgeArt.trophy => Icon(
      Icons.emoji_events_outlined,
      size: size,
      color: color,
    ),
    BadgeArt.steps => Icon(Icons.directions_walk, size: size, color: color),
    BadgeArt.streak => Icon(
      Icons.local_fire_department_outlined,
      size: size,
      color: color,
    ),
  };
}

Color badgeTileColor(BadgeArt art) => switch (art) {
  BadgeArt.letters => AppColors.badgeGold,
  BadgeArt.trophy => AppColors.badgeSage,
  BadgeArt.steps => AppColors.courseAlphabet,
  BadgeArt.streak => AppColors.iconCameraBg,
};

Color badgeSymbolColor(BadgeArt art) => switch (art) {
  BadgeArt.letters => AppColors.rust,
  BadgeArt.trophy => AppColors.masteryBar,
  BadgeArt.steps => AppColors.rust,
  BadgeArt.streak => AppColors.rust,
};

/// Small green tick in a white ring (unlocked badge).
class BadgeCheck extends StatelessWidget {
  const BadgeCheck({
    super.key,
    this.size = 14,
    this.color = AppColors.masteryBar,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.fieldFill, width: size * 0.12),
      ),
      child: Icon(Icons.check, size: size * 0.62, color: Colors.white),
    );
  }
}

/// Framed picture for a quiz question (screen 20).
///
/// TODO(signs): show a short PSL clip for every quiz question.
class QuizSignPicture extends StatelessWidget {
  const QuizSignPicture({super.key, required this.question});

  final QuizQuestion question;

  @override
  Widget build(BuildContext context) {
    final asset = question.signAsset;
    final Widget content;
    if (asset == AppAssets.quizSignLetterA) {
      // Same place as in the design.
      content = const FractionallySizedBox(
        alignment: Alignment(-0.055, -0.163),
        widthFactor: 0.349,
        heightFactor: 0.727,
        child: Image(image: AssetImage(AppAssets.quizSignLetterA)),
      );
    } else if (asset != null) {
      content = FractionallySizedBox(
        widthFactor: 0.42,
        heightFactor: 0.8,
        child: Image.asset(asset, fit: BoxFit.contain),
      );
    } else {
      content = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.sign_language_outlined,
              size: 64,
              color: AppColors.cameraIcon,
            ),
            const SizedBox(height: 8),
            Text(
              'PSL clip coming soon',
              style: AppText.robotoMono(12, color: AppColors.cameraIcon),
            ),
          ],
        ),
      );
    }
    return Semantics(
      image: true,
      label: 'Picture of the sign',
      child: AspectRatio(
        aspectRatio: 676 / 517,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(AppAssets.quizFrame, fit: BoxFit.fill),
            content,
          ],
        ),
      ),
    );
  }
}
