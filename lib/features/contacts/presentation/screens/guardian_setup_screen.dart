import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/ks_button.dart';
import '../../../../shared/widgets/ks_screen.dart';
import '../../../../shared/widgets/ks_text_field.dart';
import '../../../../shared/widgets/link_text.dart';
import '../../domain/guardian.dart';

/// 23 Guardian Setup. Save Guardian & Continue -> 08 Dashboard (Flow 2).
class GuardianSetupScreen extends StatefulWidget {
  const GuardianSetupScreen({super.key, this.initialGuardians = demoGuardians});

  /// Sample data from the design so the screen can be reviewed.
  /// TODO(contacts): load the user's saved guardians instead.
  static const List<Guardian> demoGuardians = [
    Guardian(name: 'Abbu', phone: '+92 3XX XXX 0101'),
    Guardian(name: 'Ammi', phone: '+92 3XX XXX 0102'),
  ];

  final List<Guardian> initialGuardians;

  @override
  State<GuardianSetupScreen> createState() => _GuardianSetupScreenState();
}

class _GuardianSetupScreenState extends State<GuardianSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  late final List<Guardian> _saved = [...widget.initialGuardians];
  bool _shareLocation = false;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void _comingSoon(String what) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$what coming soon')));
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.sosSetup);
    }
  }

  void _save() {
    if (_phone.text.trim().isNotEmpty && !_formKey.currentState!.validate()) {
      return;
    }
    // TODO(contacts): save the main guardian and location-sharing choice.
    context.go(AppRoutes.dashboard);
  }

  Future<void> _edit(int index) async {
    final updated = await showModalBottomSheet<Guardian>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      builder: (_) => _EditGuardianSheet(guardian: _saved[index]),
    );
    if (updated != null) setState(() => _saved[index] = updated);
  }

  @override
  Widget build(BuildContext context) {
    return KsScreen(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      // Pinned: the design is taller than most phones, and this button
      // must always be reachable.
      bottom: Padding(
        padding: const EdgeInsets.fromLTRB(25, 0, 25, 12),
        child: KsButton(
          label: 'Save Guardian & Continue',
          onPressed: _save,
          color: AppColors.terracotta,
          height: 50,
          radius: 16,
          textStyle: AppText.inter(
            13.4,
            weight: FontWeight.w500,
            color: AppColors.brownDeep,
          ),
        ),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            _TopBar(
              onBack: _back,
              onSkip: () => context.go(AppRoutes.dashboard),
            ),
            const SizedBox(height: 15),
            Text(
              'Set Your Emergency\nGuardian',
              style: AppText.inter(
                27.8,
                weight: FontWeight.w700,
                color: AppColors.brownDeep,
                height: 1.133,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 11),
            Text(
              'Who can KinSign AI notify first in case\nof an emergency?',
              style: AppText.inter(
                13,
                color: AppColors.mutedDeep,
                height: 1.54,
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Semantics(
                button: true,
                label: 'Add main guardian photo',
                child: GestureDetector(
                  onTap: () => _comingSoon('Guardian photo'),
                  child: const _DashedAvatar(),
                ),
              ),
            ),
            const SizedBox(height: 11),
            Center(
              child: Text(
                'Select Main Guardian',
                style: AppText.inter(
                  14.35,
                  weight: FontWeight.w500,
                  color: AppColors.brownDeep,
                ),
              ),
            ),
            const SizedBox(height: 7),
            KsButton(
              label: 'SELECT FROM CONTACTS',
              // TODO(contacts): pick from the phone's contacts.
              onPressed: () => _comingSoon('Contact picker'),
              color: Colors.transparent,
              border: const BorderSide(color: AppColors.outlineBorder),
              height: 45.5,
              radius: 14,
              leading: const Padding(
                padding: EdgeInsets.only(right: 18),
                child: Icon(
                  Icons.person_outline_rounded,
                  size: 24,
                  color: AppColors.outlineAccent,
                ),
              ),
              textStyle: AppText.inter(
                10.3,
                weight: FontWeight.w600,
                color: AppColors.outlineAccent,
                letterSpacing: 1.3,
              ),
            ),
            const SizedBox(height: 17),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 13, 20, 13),
              decoration: BoxDecoration(
                color: AppColors.infoBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 19,
                    color: AppColors.infoIcon,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Your main guardian is notified first when you send an '
                      'SOS. To receive in-app alerts, they need the KinSign '
                      'AI Guardian App.',
                      style: AppText.inter(
                        10.95,
                        color: AppColors.infoText,
                        height: 1.48,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 17),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(17, 12, 17, 15.5),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Guardian Contact Number:',
                    style: AppText.inter(
                      14.2,
                      weight: FontWeight.w600,
                      color: AppColors.brownDeep,
                    ),
                  ),
                  const SizedBox(height: 9.5),
                  KsTextField(
                    controller: _phone,
                    hint: '+3XX XXXXXXX',
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.done,
                    validator: Validators.phone,
                    height: 45,
                    radius: 14,
                    fillColor: AppColors.inputFill,
                    borderColor: AppColors.inputBorder,
                    borderWidth: 1,
                    iconLeft: 15,
                    textStyle: AppText.inter(12.6, color: AppColors.brownDeep),
                    hintStyle: AppText.inter(
                      12.6,
                      color: AppColors.mutedDeep,
                      letterSpacing: 0.3,
                    ),
                    suffix: Semantics(
                      button: true,
                      label: 'Choose from contacts',
                      child: GestureDetector(
                        onTap: () => _comingSoon('Contact picker'),
                        child: const Padding(
                          padding: EdgeInsets.all(4),
                          child: Icon(
                            Icons.contacts_outlined,
                            size: 22,
                            color: AppColors.mutedDeep,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 17),
            _LocationCheckbox(
              value: _shareLocation,
              onChanged: (v) => setState(() => _shareLocation = v),
            ),
            if (_saved.isNotEmpty) ...[
              const SizedBox(height: 25),
              Text(
                'Saved guardians',
                style: AppText.inter(
                  12.2,
                  weight: FontWeight.w500,
                  color: AppColors.mutedDeep,
                ),
              ),
              const SizedBox(height: 7),
              for (var i = 0; i < _saved.length; i++) ...[
                if (i > 0) const SizedBox(height: 11),
                _GuardianTile(guardian: _saved[i], onEdit: () => _edit(i)),
              ],
            ],
            const SizedBox(height: 17),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onBack, required this.onSkip});

  final VoidCallback onBack;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Semantics(
          button: true,
          label: 'Back',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onBack,
            child: const Padding(
              padding: EdgeInsets.fromLTRB(0, 6, 10, 6),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 19,
                color: AppColors.brownDeep,
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text.rich(
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            TextSpan(
              children: [
                TextSpan(
                  text: 'KinSign AI · ',
                  style: AppText.inter(
                    12.5,
                    weight: FontWeight.w500,
                    color: AppColors.mutedDeep,
                    letterSpacing: 0.6,
                  ),
                ),
                TextSpan(
                  text: 'GUARDIAN SETUP',
                  style: AppText.inter(
                    12.5,
                    weight: FontWeight.w500,
                    color: AppColors.mutedDeep,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        TextLink(
          label: 'Skip',
          onTap: onSkip,
          style: AppText.inter(
            17.5,
            weight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
        const SizedBox(width: 9),
      ],
    );
  }
}

class _DashedAvatar extends StatelessWidget {
  const _DashedAvatar();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedCirclePainter(),
      child: const SizedBox(
        width: 67,
        height: 67,
        child: Icon(Icons.add_rounded, size: 30, color: AppColors.avatarPlus),
      ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final radius = size.width / 2;
    canvas.drawCircle(centre, radius, Paint()..color = AppColors.avatarBg);

    final dash = Paint()
      ..color = AppColors.avatarDash
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    const dashes = 28;
    const sweep = 2 * math.pi / dashes;
    final rect = Rect.fromCircle(center: centre, radius: radius - 0.6);
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(rect, i * sweep, sweep * 0.55, false, dash);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LocationCheckbox extends StatelessWidget {
  const _LocationCheckbox({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: value,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: Row(
          children: [
            Container(
              width: 21,
              height: 21,
              decoration: BoxDecoration(
                color: value ? AppColors.terracotta : AppColors.white,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: value
                      ? AppColors.terracotta
                      : AppColors.checkboxBorder,
                  width: 1.2,
                ),
              ),
              child: value
                  ? const Icon(
                      Icons.check_rounded,
                      size: 17,
                      color: AppColors.white,
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Text(
              'Enable Location Sharing',
              style: AppText.inter(12.2, color: AppColors.brownDeep),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuardianTile extends StatelessWidget {
  const _GuardianTile({required this.guardian, required this.onEdit});

  final Guardian guardian;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 47.5,
      padding: const EdgeInsets.only(left: 15, right: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.phone_outlined,
            size: 21,
            color: AppColors.phoneIcon,
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  guardian.name,
                  style: AppText.inter(
                    13.8,
                    weight: FontWeight.w500,
                    color: AppColors.brownDeep,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  guardian.phone,
                  style: AppText.inter(
                    10.5,
                    color: AppColors.muted,
                    letterSpacing: 0.3,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: AppColors.editBg,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: onEdit,
              child: SizedBox(
                width: 51,
                height: 26.5,
                child: Center(
                  child: Text(
                    'Edit',
                    style: AppText.inter(
                      11.5,
                      weight: FontWeight.w500,
                      color: AppColors.editText,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditGuardianSheet extends StatefulWidget {
  const _EditGuardianSheet({required this.guardian});

  final Guardian guardian;

  @override
  State<_EditGuardianSheet> createState() => _EditGuardianSheetState();
}

class _EditGuardianSheetState extends State<_EditGuardianSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.guardian.name);
  late final _phone = TextEditingController(text: widget.guardian.phone);

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    KsTextField field(
      TextEditingController c,
      String hint, {
      TextInputType? type,
      FormFieldValidator<String>? validator,
    }) => KsTextField(
      controller: c,
      hint: hint,
      keyboardType: type,
      validator: validator,
      height: 48,
      radius: 14,
      fillColor: AppColors.inputFill,
      borderColor: AppColors.inputBorder,
      borderWidth: 1,
      iconLeft: 15,
      textStyle: AppText.inter(15.5, color: AppColors.brownDeep),
      hintStyle: AppText.inter(15.5, color: AppColors.mutedDeep),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        25,
        20,
        25,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Edit guardian',
              style: AppText.inter(
                20,
                weight: FontWeight.w700,
                color: AppColors.brownDeep,
              ),
            ),
            const SizedBox(height: 16),
            field(
              _name,
              'Name',
              type: TextInputType.name,
              validator: (v) => Validators.required(v, field: 'Name'),
            ),
            const SizedBox(height: 12),
            field(
              _phone,
              'Phone number',
              type: TextInputType.phone,
              validator: (v) => Validators.required(v, field: 'Phone'),
            ),
            const SizedBox(height: 20),
            KsButton(
              label: 'Save',
              onPressed: () {
                if (!_formKey.currentState!.validate()) return;
                Navigator.of(context).pop(
                  widget.guardian.copyWith(
                    name: _name.text.trim(),
                    phone: _phone.text.trim(),
                  ),
                );
              },
              color: AppColors.terracotta,
              height: 50,
              radius: 16,
              textStyle: AppText.inter(
                16.5,
                weight: FontWeight.w500,
                color: AppColors.brownDeep,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
