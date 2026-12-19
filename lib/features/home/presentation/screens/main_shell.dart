import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/main_bottom_bar.dart';

/// Main app shell after sign-in: the five tabs and the bottom bar.
///
/// Each tab keeps its own navigation stack and state (go_router
/// StatefulShellRoute). Hidden tabs get `TickerMode(enabled: false)`, which
/// the Translate tab uses to turn the camera off.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: MainBottomBar(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => navigationShell.goBranch(
          index,
          // Tapping the current tab again goes back to its first screen.
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}
