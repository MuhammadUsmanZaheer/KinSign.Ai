import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../providers/profile_providers.dart';
import '../widgets/profile_widgets.dart';

/// 09 Profile (Profile tab): photo, name, role, learning stats and the menu.
///   Edit Profile Details -> 11, Learning Progress & History -> 10,
///   Manage Emergency Contacts -> 17 (Flow 4), App Settings / gear -> 12,
///   Help & Support -> 11's Help & Support section, Log Out -> 05 Sign In.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _changePhoto(BuildContext context, WidgetRef ref) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.cream,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    String? path;
    try {
      path = await ref.read(photoPickerProvider)(source);
    } on Exception {
      if (context.mounted) {
        showProfileMessage(context, 'Could not open the camera or gallery.');
      }
      return;
    }
    final user = ref.read(sessionProvider);
    if (path == null || user == null) return;
    // TODO(firebase): upload to Storage and save the URL in users/{uid}.
    ref.read(sessionProvider.notifier).update(user.copyWith(photoPath: path));
  }

  Future<void> _logOut(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cream,
        title: const Text('Log out?'),
        content: const Text(
          'You will need to sign in again to use KinSign AI.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    // TODO(auth): FirebaseAuth.instance.signOut().
    ref.read(sessionProvider.notifier).signOut();
    // go() replaces the whole history, so Back can't return to the app.
    context.go(AppRoutes.signIn);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionProvider);
    final summary = ref.watch(learningSummaryProvider);
    if (user == null) return const Scaffold(backgroundColor: AppColors.cream);

    Widget stat(String value, String label, {bool accent = false}) => Expanded(
      child: Semantics(
        container: true,
        label: '$label: $value',
        excludeSemantics: true,
        child: ProfileCard(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 13),
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: pInter(
                    22,
                    weight: FontWeight.w700,
                    color: accent ? AppColors.terracotta : AppColors.brownDeep,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: pInter(11.5, color: AppColors.mutedInter),
              ),
            ],
          ),
        ),
      ),
    );

    final menu = <(IconData, String, VoidCallback, bool)>[
      (
        Icons.person_outline,
        'Edit Profile Details',
        () => context.push(AppRoutes.editProfile),
        false,
      ),
      (
        Icons.bar_chart,
        'Learning Progress & History',
        () => context.push(AppRoutes.learningHistory),
        false,
      ),
      (
        Icons.emergency_share_outlined,
        'Manage Emergency Contacts',
        () => context.push(AppRoutes.sosSettings),
        true,
      ),
      (
        Icons.settings_outlined,
        'App Settings',
        () => context.push(AppRoutes.appSettings),
        false,
      ),
      (
        Icons.help_outline,
        'Help & Support',
        () => context.push(AppRoutes.helpSupport),
        false,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(21, 3, 21, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'KinSign AI · PROFILE',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: pInter(
                      13.5,
                      weight: FontWeight.w600,
                      letterSpacing: 2.2,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'App Settings',
                  onPressed: () => context.push(AppRoutes.appSettings),
                  icon: const Icon(
                    Icons.settings_outlined,
                    size: 26,
                    color: AppColors.brownDeep,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Center(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  UserAvatar(user: user),
                  Positioned(
                    right: -2,
                    bottom: 0,
                    child: Tooltip(
                      message: 'Change profile photo',
                      child: Semantics(
                        container: true,
                        button: true,
                        label: 'Change profile photo',
                        excludeSemantics: true,
                        child: GestureDetector(
                          onTap: () => _changePhoto(context, ref),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.terracotta,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.white,
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.photo_camera_outlined,
                              size: 16,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Semantics(
              header: true,
              child: Text(
                user.name,
                textAlign: TextAlign.center,
                style: pInter(21, weight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${user.role.label} · '
              '${summary.lessonsDone > 0 ? 'Active Learner' : 'New Learner'}',
              textAlign: TextAlign.center,
              style: pInter(12.5, color: AppColors.mutedInter),
            ),
            const SizedBox(height: 30),
            Row(
              children: [
                stat('${summary.coursesStarted}', 'Courses'),
                const SizedBox(width: 11),
                stat(summary.streakLabel, 'Streak', accent: true),
                const SizedBox(width: 11),
                stat(
                  '${summary.badgesUnlocked}/${summary.badgesTotal}',
                  'Badges',
                ),
              ],
            ),
            const SizedBox(height: 25),
            for (final (i, (icon, label, onTap, sos)) in menu.indexed)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 9.5),
                child: MenuRow(
                  icon: icon,
                  label: label,
                  onTap: onTap,
                  tileColor: sos ? AppColors.badgeBg : AppColors.editBg,
                  iconColor: sos ? AppColors.terracotta : AppColors.phoneIcon,
                ),
              ),
            const SizedBox(height: 22),
            Semantics(
              container: true,
              button: true,
              label: 'Log Out',
              excludeSemantics: true,
              child: Material(
                color: AppColors.editBg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: AppColors.badgeBg, width: 1.2),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _logOut(context, ref),
                  child: SizedBox(
                    height: 49,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.logout,
                          size: 20,
                          color: AppColors.rust,
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            'Log Out',
                            style: pInter(
                              15,
                              weight: FontWeight.w600,
                              color: AppColors.rust,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
