import 'package:flutter/material.dart';

/// Row of page-indicator dots.
class PageDots extends StatelessWidget {
  const PageDots({
    super.key,
    required this.count,
    required this.index,
    required this.activeColor,
    required this.inactiveColor,
    this.size = 8,
    this.spacing = 13,
  });

  final int count;
  final int index;
  final Color activeColor;
  final Color inactiveColor;
  final double size;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Page ${index + 1} of $count',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) SizedBox(width: spacing),
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i == index ? activeColor : inactiveColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
