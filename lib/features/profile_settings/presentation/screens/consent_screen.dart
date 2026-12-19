import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/ks_button.dart';
import '../../../../shared/widgets/ks_screen.dart';
import '../../../../shared/widgets/link_text.dart';

/// 25 Consent (NEW). Permission choices and agreement -> 13 SOS Setup.
class ConsentScreen extends StatefulWidget {
  const ConsentScreen({super.key});

  @override
  State<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends State<ConsentScreen> {
  bool _camera = true;
  bool _location = true;
  bool _microphone = true;
  bool _improve = false;

  /// Not pre-ticked: consent must be an active choice.
  bool _agreed = false;

  void _continue() {
    // TODO(permissions): request the chosen OS permissions and store consent.
    context.push(AppRoutes.sosSetup);
  }

  void _showPolicy(String title) {
    // TODO(legal): open the real Privacy Policy / Terms of Use.
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$title coming soon')));
  }

  @override
  Widget build(BuildContext context) {
    final body = AppText.outfit(14.3, color: const Color(0xFF2E271F));
    final link = AppText.outfit(
      14.3,
      weight: FontWeight.w700,
      color: AppColors.link,
      decoration: TextDecoration.underline,
    );

    return KsScreen(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 1),
                child: Text('KinSign AI', style: AppText.outfit(22.8)),
              ),
              const Spacer(),
              Container(
                height: 28,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.badgeBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'PRIVACY',
                  style: AppText.outfit(
                    12,
                    weight: FontWeight.w700,
                    color: AppColors.badgeText,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Before we start',
            style: AppText.outfit(
              32,
              weight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            'KinSign AI needs a few permissions. You can change them any '
            'time in Settings.',
            style: AppText.outfit(
              16.15,
              color: AppColors.mutedOutfit,
              height: 1.635,
            ),
          ),
          const SizedBox(height: 19),
          _PermissionCard(
            icon: Icons.photo_camera_outlined,
            iconColor: AppColors.iconCamera,
            iconBg: AppColors.iconCameraBg,
            title: 'Camera',
            body:
                'Reads your signs. Video stays on your phone and is not '
                'saved.',
            value: _camera,
            onChanged: (v) => setState(() => _camera = v),
          ),
          const SizedBox(height: 10),
          _PermissionCard(
            icon: Icons.location_on_outlined,
            iconColor: AppColors.iconLocation,
            iconBg: AppColors.iconLocationBg,
            title: 'Location',
            body:
                'Shared with your guardians only while an SOS alert is '
                'active.',
            value: _location,
            onChanged: (v) => setState(() => _location = v),
          ),
          const SizedBox(height: 10),
          _PermissionCard(
            icon: Icons.mic_none_rounded,
            iconColor: AppColors.iconMic,
            iconBg: AppColors.iconMicBg,
            title: 'Microphone',
            body: "Turns the hearing person's speech into captions.",
            value: _microphone,
            onChanged: (v) => setState(() => _microphone = v),
          ),
          const SizedBox(height: 11),
          _PermissionCard(
            icon: Icons.notes_rounded,
            iconColor: AppColors.iconHelp,
            iconBg: AppColors.iconHelpBg,
            title: 'Help improve signs',
            body:
                'Optional. Share hand-point data (no video) to train the '
                'model.',
            value: _improve,
            onChanged: (v) => setState(() => _improve = v),
          ),
          const SizedBox(height: 13),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(13, 11, 14, 11),
            decoration: BoxDecoration(
              color: AppColors.noticeBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.error_outline_rounded,
                    size: 19,
                    color: AppColors.noticeIcon,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Text(
                    'Under 18? A parent or guardian must also agree. '
                    "We'll send them a confirmation request.",
                    style: AppText.outfit(
                      13,
                      color: const Color(0xFF544D47),
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BrownCheckbox(
                value: _agreed,
                onChanged: (v) => setState(() => _agreed = v),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Wrap(
                    children: [
                      Text('I agree to the ', style: body),
                      TextLink(
                        label: 'Privacy Policy',
                        style: link,
                        onTap: () => _showPolicy('Privacy Policy'),
                      ),
                      Text(' and ', style: body),
                      TextLink(
                        label: 'Terms of Use',
                        style: link,
                        onTap: () => _showPolicy('Terms of Use'),
                      ),
                      Text('.', style: body),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          const SizedBox(height: 24),
          KsButton(
            label: 'Allow & Continue',
            onPressed: _agreed ? _continue : null,
            color: AppColors.terracotta,
            height: 61,
            radius: 30.5,
            textStyle: AppText.outfit(
              17.5,
              weight: FontWeight.w700,
              color: const Color(0xFF3A1C10),
            ),
          ),
          const SizedBox(height: 15),
          Center(
            child: TextLink(
              label: 'Not now',
              // Skips the optional permissions; the app asks again when a
              // feature needs one.
              onTap: () => context.push(AppRoutes.sosSetup),
              style: AppText.outfit(15, color: const Color(0xFF5F6B70)),
            ),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.body,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String body;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Container(
        // Min height from the design; grows with large system font sizes.
        constraints: const BoxConstraints(minHeight: 90.5),
        padding: const EdgeInsets.fromLTRB(16, 10, 15, 10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.consentCardBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppText.outfit(
                      16,
                      weight: FontWeight.w700,
                      color: const Color(0xFF1A1915),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    body,
                    style: AppText.outfit(
                      13,
                      color: const Color(0xFF51504E),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            _Toggle(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

/// Flat green toggle matching the design (no Material thumb shadow).
class _Toggle extends StatelessWidget {
  const _Toggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 48,
          height: 27,
          padding: const EdgeInsets.all(3),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          decoration: BoxDecoration(
            color: value ? AppColors.toggleOn : AppColors.toggleOff,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Container(
            width: 21,
            height: 21,
            decoration: const BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

class _BrownCheckbox extends StatelessWidget {
  const _BrownCheckbox({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: value,
      label: 'I agree to the Privacy Policy and Terms of Use',
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: Container(
          width: 25,
          height: 25,
          decoration: BoxDecoration(
            color: value ? AppColors.checkboxFill : AppColors.white,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(
              color: value ? AppColors.checkboxFill : AppColors.checkboxBorder,
              width: 1.5,
            ),
          ),
          child: value
              ? const Icon(
                  Icons.check_rounded,
                  size: 20,
                  color: AppColors.white,
                )
              : null,
        ),
      ),
    );
  }
}
