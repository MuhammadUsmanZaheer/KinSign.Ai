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

/// 13 Emergency SOS Setup. Up to 3 contacts -> 23 Guardian Setup.
class SosSetupScreen extends StatefulWidget {
  const SosSetupScreen({super.key});

  static const int maxContacts = 3;

  @override
  State<SosSetupScreen> createState() => _SosSetupScreenState();
}

class _ContactControllers {
  final name = TextEditingController();
  final phone = TextEditingController();

  void dispose() {
    name.dispose();
    phone.dispose();
  }
}

class _SosSetupScreenState extends State<SosSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final List<_ContactControllers> _contacts = [_ContactControllers()];

  @override
  void dispose() {
    for (final c in _contacts) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _canAdd => _contacts.length < SosSetupScreen.maxContacts;

  void _addContact() {
    if (!_canAdd) return;
    setState(() => _contacts.add(_ContactControllers()));
  }

  void _testAlert() {
    // TODO(sos): send a real test notification to the saved contacts.
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Test only: no alert was sent to your contacts.'),
        ),
      );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    // TODO(sos): save the emergency contacts.
    context.push(AppRoutes.guardianSetup);
  }

  /// A contact row is optional, but if one field is filled the other must be.
  String? _validateName(_ContactControllers c, String? v) =>
      c.phone.text.trim().isNotEmpty && (v ?? '').trim().isEmpty
      ? 'Enter a contact name'
      : null;

  String? _validatePhone(_ContactControllers c, String? v) {
    if ((v ?? '').trim().isEmpty) {
      return c.name.text.trim().isNotEmpty ? 'Enter a phone number' : null;
    }
    return Validators.phone(v);
  }

  @override
  Widget build(BuildContext context) {
    final hint = AppText.nunito(15, color: AppColors.softHint);
    final input = AppText.nunito(15, color: AppColors.brown);

    KsTextField field(
      TextEditingController c,
      String label, {
      TextInputType? type,
      FormFieldValidator<String>? validator,
    }) => KsTextField(
      controller: c,
      hint: label,
      keyboardType: type,
      validator: validator,
      textInputAction: TextInputAction.next,
      height: 51.5,
      radius: 12,
      fillColor: AppColors.softFieldFill,
      iconLeft: 16,
      hintAtTop: true,
      topPadding: 7,
      textStyle: input,
      hintStyle: hint,
    );

    return KsScreen(
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 33),
                child: TextLink(
                  label: 'Skip',
                  onTap: () => context.push(AppRoutes.guardianSetup),
                  style: AppText.nunito(14.2, color: Colors.black),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Emergency SOS Setup',
              style: AppText.nunito(23.7, weight: FontWeight.w800),
            ),
            const SizedBox(height: 38),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                'Add emergency contacts to notify instantly in critical '
                'situations.',
                textAlign: TextAlign.center,
                style: AppText.nunito(13.2, color: Colors.black),
              ),
            ),
            const Spacer(flex: 113),
            Padding(
              padding: const EdgeInsets.only(left: 33, right: 29.5),
              child: Column(
                children: [
                  for (var i = 0; i < _contacts.length; i++) ...[
                    if (i > 0) const SizedBox(height: 28),
                    field(
                      _contacts[i].name,
                      'Contact Name',
                      type: TextInputType.name,
                      validator: (v) => _validateName(_contacts[i], v),
                    ),
                    const SizedBox(height: 18),
                    field(
                      _contacts[i].phone,
                      'Phone Number',
                      type: TextInputType.phone,
                      validator: (v) => _validatePhone(_contacts[i], v),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 29),
            Align(
              alignment: const Alignment(-0.1, 0),
              child: Opacity(
                opacity: _canAdd ? 1 : 0.4,
                child: TextLink(
                  label: '+ Add Another Contact',
                  onTap: _addContact,
                  style: AppText.nunito(
                    13.1,
                    weight: FontWeight.w600,
                    color: AppColors.linkBlue,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: const Alignment(-0.06, 0),
              child: Text(
                'YOU CAN ADD ONLY 3 CONTACTS',
                style: AppText.nunito(
                  13.4,
                  color: Colors.black,
                  letterSpacing: 0.2,
                ),
              ),
            ),
            const Spacer(flex: 95),
            Padding(
              padding: const EdgeInsets.only(left: 32, right: 32.5),
              child: KsButton(
                label: 'Test SOS Alert',
                leading: const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Text('🚨', style: TextStyle(fontSize: 19)),
                ),
                onPressed: _testAlert,
                color: AppColors.sosRed,
                height: 52,
                radius: 12,
                textStyle: AppText.nunito(
                  20.8,
                  weight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ),
            const Spacer(flex: 101),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 29.5),
              child: KsButton(
                label: 'Save & Continue',
                onPressed: _save,
                color: AppColors.peach,
                height: 60.5,
                radius: 30.25,
                textStyle: AppText.nunito(18.5, weight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
