import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';

/// Overlay on the camera box in the Sign Again state (29): the dashed frame
/// the hands should stay inside, the tracked hand landmarks, and the AI
/// confidence bar.
///
/// TODO(camera): draw the real landmarks from the hand-tracking model
/// instead of this fixed sample hand.
class HandGuide extends StatelessWidget {
  const HandGuide({super.key, required this.confidence});

  final double confidence;

  @override
  Widget build(BuildContext context) {
    final percent = (confidence * 100).round();
    return Stack(
      children: [
        Positioned.fill(
          bottom: 36,
          child: ExcludeSemantics(
            child: CustomPaint(painter: _HandGuidePainter()),
          ),
        ),
        Positioned(
          left: 13,
          right: 12,
          bottom: 12,
          child: Semantics(
            label: 'AI confidence $percent percent, not sure',
            excludeSemantics: true,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 7, 12, 9),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'AI confidence',
                            style: AppText.outfit(
                              12,
                              weight: FontWeight.w500,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        Text(
                          '$percent% · not sure',
                          style: AppText.outfit(
                            12,
                            weight: FontWeight.w600,
                            color: AppColors.badgeText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: confidence,
                        minHeight: 6,
                        color: AppColors.terracotta,
                        backgroundColor: AppColors.toggleOff,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HandGuidePainter extends CustomPainter {
  // Sample hand, as fractions of the frame (wrist first).
  static const _wrist = Offset(0.48, 1.0);
  static const _palm = Offset(0.43, 0.6);
  static const _tips = [
    Offset(0.17, 0.32), // thumb
    Offset(0.36, 0.2),
    Offset(0.53, 0.14),
    Offset(0.71, 0.2),
    Offset(0.79, 0.38),
  ];
  static const _thumbJoint = Offset(0.24, 0.7);

  @override
  void paint(Canvas canvas, Size size) {
    // Dashed frame the hands should stay inside.
    final frame = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2 + 4),
      width: 122,
      height: size.height - 4,
    );
    final rrect = RRect.fromRectAndRadius(frame, const Radius.circular(12));
    final dash = Paint()
      ..color = AppColors.terracotta
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (final metric in (Path()..addRRect(rrect)).computeMetrics()) {
      for (double d = 0; d < metric.length; d += 10) {
        canvas.drawPath(metric.extractPath(d, d + 5.5), dash);
      }
    }

    // Landmarks inside the frame.
    final hand = Rect.fromLTWH(
      frame.left + 6,
      frame.top + 22,
      frame.width - 12,
      frame.height - 22,
    );
    Offset at(Offset f) =>
        Offset(hand.left + f.dx * hand.width, hand.top + f.dy * hand.height);

    final bone = Paint()
      ..color = AppColors.landmark
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    final palm = at(_palm);
    canvas.drawLine(at(_wrist), palm, bone);
    canvas.drawLine(at(_thumbJoint), at(_tips.first), bone);
    for (final tip in _tips.skip(1)) {
      canvas.drawLine(palm, at(tip), bone);
    }
    // Motion blur on the thumb: the reason the AI was not sure.
    canvas.drawLine(
      at(_thumbJoint),
      at(_wrist),
      Paint()
        ..color = AppColors.ink
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );

    final fill = Paint()..color = Colors.white;
    final ring = Paint()
      ..color = AppColors.landmark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (final p in [palm, at(_thumbJoint), at(_wrist), ..._tips.map(at)]) {
      canvas.drawCircle(p, 4.5, fill);
      canvas.drawCircle(p, 4.5, ring);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
