import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/ks_button.dart';
import '../../../../shared/widgets/ks_screen.dart';
import '../../../../shared/widgets/ks_text_field.dart';
import '../../../../shared/widgets/link_text.dart';
import '../../domain/user_role.dart';
import '../providers/session_provider.dart';

/// 07 Select Role.
/// Deaf / Mute -> 25 Consent. Guardian -> 28 Guardian Home (Flow 4).
class SelectRoleScreen extends StatefulWidget {
  const SelectRoleScreen({super.key});

  @override
  State<SelectRoleScreen> createState() => _SelectRoleScreenState();
}

class _SelectRoleScreenState extends State<SelectRoleScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  UserRole? _role;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _next() {
    final role = _role;
    if (role == null) return;
    // TODO(auth): save the role to the user's profile in Firestore.
    ProviderScope.containerOf(
      context,
      listen: false,
    ).read(sessionProvider.notifier).setRole(role);
    if (role.isGuardian) {
      context.go(AppRoutes.guardianHome);
    } else {
      context.push(AppRoutes.consent);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hint = AppText.nunito(13, color: AppColors.softHint);

    return KsScreen(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 29.5),
              child: TextLink(
                label: 'Skip',
                onTap: () => context.go(AppRoutes.dashboard),
                style: AppText.nunito(
                  14.5,
                  weight: FontWeight.w600,
                  color: AppColors.slate,
                ),
              ),
            ),
          ),
          const _Header(),
          const SizedBox(height: 4),
          Text(
            'Log in to continue your sign language journey',
            textAlign: TextAlign.center,
            style: AppText.nunito(
              13.3,
              weight: FontWeight.w500,
              color: AppColors.slate,
            ),
          ),
          const Spacer(flex: 92),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'Select Your Role(Must Choose one)',
              maxLines: 1,
              style: AppText.nunito(
                24.5,
                weight: FontWeight.w800,
                color: Colors.black,
              ),
            ),
          ),
          const SizedBox(height: 56),
          Padding(
            padding: const EdgeInsets.only(left: 5, right: 3),
            child: Row(
              children: [
                Expanded(
                  child: _RoleCard(
                    role: UserRole.deaf,
                    selected: _role == UserRole.deaf,
                    onTap: () => setState(() => _role = UserRole.deaf),
                  ),
                ),
                const SizedBox(width: 11.5),
                Expanded(
                  child: _RoleCard(
                    role: UserRole.mute,
                    selected: _role == UserRole.mute,
                    onTap: () => setState(() => _role = UserRole.mute),
                  ),
                ),
                const SizedBox(width: 11.5),
                Expanded(
                  child: _RoleCard(
                    role: UserRole.guardian,
                    selected: _role == UserRole.guardian,
                    onTap: () => setState(() => _role = UserRole.guardian),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(flex: 65),
          Padding(
            padding: const EdgeInsets.only(left: 25, right: 37.5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 2),
                  child: Image.asset(
                    AppAssets.mascotYellow,
                    width: 29.5,
                    height: 36,
                  ),
                ),
                KsTextField(
                  controller: _email,
                  hint: 'Enter your email',
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  height: 50,
                  radius: 12,
                  fillColor: AppColors.softFieldFill,
                  iconLeft: 6,
                  hintAtTop: true,
                  topPadding: 6,
                  textStyle: AppText.nunito(15, color: AppColors.brown),
                  hintStyle: hint,
                ),
                const SizedBox(height: 19.5),
                Stack(
                  children: [
                    KsTextField(
                      controller: _password,
                      hint: 'Enter your password *********',
                      obscure: true,
                      showObscureToggle: false,
                      textInputAction: TextInputAction.done,
                      height: 50,
                      radius: 12,
                      fillColor: AppColors.softFieldFill,
                      iconLeft: 6,
                      hintAtTop: true,
                      topPadding: 6,
                      textStyle: AppText.nunito(15, color: AppColors.brown),
                      hintStyle: hint,
                    ),
                    Positioned(
                      right: 5.5,
                      bottom: 4,
                      child: TextLink(
                        label: 'Forgot password?',
                        onTap: () => context.push(AppRoutes.forgotPassword),
                        style: AppText.nunito(
                          13.4,
                          weight: FontWeight.w500,
                          color: AppColors.linkNavy,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 21),
          Padding(
            padding: const EdgeInsets.only(left: 25, right: 33.5),
            child: KsButton(
              label: 'Next',
              onPressed: _role == null ? null : _next,
              color: AppColors.peach,
              height: 60,
              radius: 30,
              textStyle: AppText.nunito(17.5, weight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

/// "Welcome !" with the waving bear to its right.
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 68,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final centre = constraints.maxWidth / 2;
          return Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 29,
                child: Text(
                  'Welcome !',
                  textAlign: TextAlign.center,
                  style: AppText.nunito(
                    23.6,
                    weight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),
              ),
              Positioned(
                left: centre + 92,
                top: 0,
                child: Image.asset(
                  AppAssets.mascotBear,
                  width: 68.5,
                  height: 68,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.role,
    required this.selected,
    required this.onTap,
  });

  final UserRole role;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = AppText.nunito(
      25,
      weight: FontWeight.w800,
      color: Colors.black,
      height: 1.38,
    );

    final (color, picture, picWidth, picHeight, picTop, text) = switch (role) {
      UserRole.deaf => (
        AppColors.roleDeaf,
        AppAssets.roleDeaf,
        106.0,
        75.5,
        10.0,
        'Deaf\nUser',
      ),
      UserRole.mute => (
        AppColors.roleMute,
        AppAssets.roleMute,
        81.5,
        80.5,
        8.0,
        'Mute\nUser',
      ),
      UserRole.guardian => (
        AppColors.roleGuardian,
        AppAssets.roleGuardian,
        96.0,
        96.0,
        7.0,
        'Guardian',
      ),
    };

    return Semantics(
      button: true,
      selected: selected,
      label: text.replaceAll('\n', ' '),
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 168,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.brownDeep : Colors.transparent,
              width: 2.5,
            ),
          ),
          child: Column(
            children: [
              SizedBox(height: picTop - 2.5),
              Image.asset(picture, width: picWidth, height: picHeight),
              Expanded(
                child: Align(
                  alignment: switch (role) {
                    UserRole.deaf => const Alignment(-1, -0.1),
                    UserRole.mute => const Alignment(0, -0.1),
                    UserRole.guardian => Alignment.topCenter,
                  },
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: role == UserRole.deaf ? 22.5 : 0,
                    ),
                    child: Text(
                      text,
                      textAlign: role == UserRole.deaf
                          ? TextAlign.left
                          : TextAlign.center,
                      style: label,
                    ),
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
