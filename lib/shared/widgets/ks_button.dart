import 'package:flutter/material.dart';

/// Filled button used across the designs. Shape, colour and label style vary
/// per screen, so they are all parameters.
class KsButton extends StatelessWidget {
  const KsButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.color,
    required this.textStyle,
    this.height = 60,
    this.radius = 30,
    this.width,
    this.border,
    this.leading,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final TextStyle textStyle;
  final double height;
  final double radius;
  final double? width;
  final BorderSide? border;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: border ?? BorderSide.none,
    );
    return Semantics(
      button: true,
      enabled: enabled,
      child: SizedBox(
        width: width ?? double.infinity,
        height: height,
        child: Opacity(
          opacity: enabled ? 1 : 0.5,
          child: Material(
            color: color,
            shape: shape,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ?leading,
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(label, style: textStyle, maxLines: 1),
                        ),
                      ),
                    ),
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
