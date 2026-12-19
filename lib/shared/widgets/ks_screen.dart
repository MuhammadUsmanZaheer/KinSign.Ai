import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';

/// Base layout for the full-screen designs.
///
/// Content fills the screen height so `Spacer`s spread it like the design on
/// tall phones, and scrolls on short phones or when the keyboard is open.
class KsScreen extends StatelessWidget {
  const KsScreen({
    super.key,
    required this.child,
    this.background = AppColors.cream,
    this.padding = EdgeInsets.zero,
    this.bottom,
  });

  final Widget child;
  final Color background;
  final EdgeInsetsGeometry padding;

  /// Optional widget pinned below the scrolling content (e.g. the main
  /// button on a long form), so it is always visible.
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final scroll = KsFillScroll(padding: padding, child: child);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: background,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: background,
        body: SafeArea(
          child: bottom == null
              ? scroll
              : Column(
                  children: [
                    Expanded(child: scroll),
                    bottom!,
                  ],
                ),
        ),
      ),
    );
  }
}

/// Scroll view whose child is at least as tall as the viewport.
class KsFillScroll extends StatelessWidget {
  const KsFillScroll({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(padding: padding, child: child),
        ),
      ],
    );
  }
}
