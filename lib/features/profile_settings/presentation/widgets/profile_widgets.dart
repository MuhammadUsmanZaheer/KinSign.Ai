import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../auth/domain/app_user.dart';

/// Inter text in the colours of the Flow 5 designs.
TextStyle pInter(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = AppColors.brownDeep,
  double? height,
  double? letterSpacing,
}) => AppText.inter(
  size,
  weight: weight,
  color: color,
  height: height,
  letterSpacing: letterSpacing,
);

void showProfileMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Goes back one screen, or to the Profile tab when there is none.
void profileBack(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(AppRoutes.profile);
  }
}

/// White rounded back button and page title (11, 10, 12).
class BackTitle extends StatelessWidget {
  const BackTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(17, 7, 20, 0),
      child: Row(
        children: [
          Tooltip(
            message: 'Back',
            child: Semantics(
              container: true,
              button: true,
              label: 'Back',
              excludeSemantics: true,
              child: Material(
                color: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: AppColors.cardBorder),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => profileBack(context),
                  child: const SizedBox.square(
                    dimension: 41,
                    child: Icon(
                      Icons.arrow_back,
                      size: 21,
                      color: AppColors.brownDeep,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: pInter(20, weight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}

/// White card with a soft border.
class ProfileCard extends StatelessWidget {
  const ProfileCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = AppColors.white,
    this.radius = 18,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: AppColors.cardBorder),
    ),
    child: child,
  );
}

/// Rounded square behind a menu icon.
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    this.background = AppColors.editBg,
    this.color = AppColors.phoneIcon,
    this.size = 33,
  });

  final IconData icon;
  final Color background;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(9),
    ),
    child: Icon(icon, size: size * 0.56, color: color),
  );
}

/// "Edit Profile Details  >" rows on 09.
class MenuRow extends StatelessWidget {
  const MenuRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.tileColor = AppColors.editBg,
    this.iconColor = AppColors.phoneIcon,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color tileColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.cardBorder),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 53),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 9, 14, 9),
              child: Row(
                children: [
                  IconTile(icon: icon, background: tileColor, color: iconColor),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Text(
                      label,
                      style: pInter(14, weight: FontWeight.w500),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    size: 22,
                    color: AppColors.mutedInter,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Section title and grey subtitle ("Personal information").
class SectionHeading extends StatelessWidget {
  const SectionHeading({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: pInter(16.5, weight: FontWeight.w600)),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(subtitle!, style: pInter(12, color: AppColors.mutedInter)),
        ],
      ],
    );
  }
}

/// Green on/off switch row, like the SOS settings switches.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: pInter(13.5, weight: FontWeight.w500)),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: pInter(11.5, color: AppColors.mutedInter),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Semantics(
                  toggled: value,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 43,
                    height: 26,
                    padding: const EdgeInsets.all(3),
                    alignment: value
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    decoration: BoxDecoration(
                      color: value ? AppColors.toggleOn : AppColors.toggleOff,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Round photo (picked file, the demo photo, or initials).
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.user, this.size = 94});

  final AppUser user;
  final double size;

  @override
  Widget build(BuildContext context) {
    final path = user.photoPath;
    final Widget image;
    if (path != null && File(path).existsSync()) {
      image = Image.file(File(path), fit: BoxFit.cover);
    } else if (user.id == 'misbah') {
      image = Image.asset(AppAssets.profileDemoPhoto, fit: BoxFit.cover);
    } else {
      image = ColoredBox(
        color: AppColors.avatarBg,
        child: Center(
          child: Text(
            user.name.isEmpty ? '?' : user.name.characters.first.toUpperCase(),
            style: pInter(size * 0.4, weight: FontWeight.w700),
          ),
        ),
      );
    }
    return Semantics(
      image: true,
      label: 'Profile photo of ${user.name}',
      child: Container(
        width: size + 8,
        height: size + 8,
        padding: const EdgeInsets.all(4),
        decoration: const BoxDecoration(
          color: AppColors.avatarBg,
          shape: BoxShape.circle,
        ),
        child: ClipOval(child: ExcludeSemantics(child: image)),
      ),
    );
  }
}
