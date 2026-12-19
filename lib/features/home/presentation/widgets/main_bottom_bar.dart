import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';

/// One tab of the main bottom bar.
class MainTab {
  const MainTab(this.label, this.asset, this.semanticLabel);

  final String label;
  final String asset;
  final String semanticLabel;
}

/// The tabs in shell order (must match the branches in app_router.dart).
const List<MainTab> mainTabs = [
  MainTab('Home', AppAssets.navHome, 'Home'),
  MainTab('Translate Voice', AppAssets.navVoice, 'Translate signs to voice'),
  MainTab('Translate Text', AppAssets.navText, 'Translate text to signs'),
  MainTab('Learnings', AppAssets.navLearn, 'Learn sign language'),
  MainTab('Profile', AppAssets.navProfile, 'Profile'),
];

/// Pink bottom bar from the dashboard design, shared by every tab.
class MainBottomBar extends StatelessWidget {
  const MainBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.navBar,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              for (var i = 0; i < mainTabs.length; i++)
                Expanded(
                  child: _TabButton(
                    tab: mainTabs[i],
                    selected: i == currentIndex,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final MainTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: tab.semanticLabel,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(top: 3, bottom: 2),
          child: Column(
            children: [
              Expanded(child: Image.asset(tab.asset, fit: BoxFit.contain)),
              const SizedBox(height: 1),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  tab.label,
                  maxLines: 1,
                  style: AppText.nunito(
                    11,
                    weight: selected ? FontWeight.w800 : FontWeight.w700,
                    color: selected ? AppColors.ink : AppColors.brown,
                    height: 1.1,
                    decoration: selected ? TextDecoration.underline : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
