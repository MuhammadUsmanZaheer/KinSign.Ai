import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../../../contacts/domain/contacts_repository.dart';
import '../../../contacts/domain/guardian.dart';
import '../../../contacts/presentation/widgets/contact_sheet.dart';
import '../../../sos/presentation/providers/sos_providers.dart';
import '../providers/profile_providers.dart';
import '../widgets/profile_widgets.dart';

/// 11 Edit Profile & Details: name / email / phone, emergency contacts
/// (the same list as 17 SOS Settings, max 3) and Help & Support.
/// Changes are kept on this screen until "Save Changes".
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key, this.showHelp = false});

  /// Opened from "Help & Support" on 09: scroll to that section.
  final bool showHelp;

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _helpKey = GlobalKey();
  late final _user = ref.read(sessionProvider);
  late final _name = TextEditingController(text: _user?.name);
  late final _email = TextEditingController(text: _user?.email);
  late final _phone = TextEditingController(text: _user?.phone);
  late final List<Guardian> _contacts = [...ref.read(contactsProvider)];

  @override
  void initState() {
    super.initState();
    if (widget.showHelp) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final help = _helpKey.currentContext;
        if (help != null && help.mounted) {
          Scrollable.ensureVisible(
            help,
            duration: const Duration(milliseconds: 350),
            alignment: 0.1,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _editContact([int? index]) async {
    final result = await showModalBottomSheet<ContactEdit>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      builder: (context) =>
          ContactSheet(initial: index == null ? null : _contacts[index]),
    );
    if (result == null) return;
    setState(() {
      if (result.remove) {
        _contacts.removeAt(index!);
      } else if (index == null) {
        _contacts.add(result.guardian!);
      } else {
        _contacts[index] = result.guardian!;
      }
    });
  }

  Future<void> _open(Uri uri, String failure) async {
    var ok = false;
    try {
      ok = await ref.read(linkLauncherProvider)(uri);
    } on Exception {
      ok = false;
    }
    if (!ok && mounted) showProfileMessage(context, failure);
  }

  Future<void> _save() async {
    final user = _user;
    if (user == null || !_form.currentState!.validate()) return;
    final email = _email.text.trim();
    final phone = _phone.text.trim();
    // TODO(firebase): write users/{uid} (name, email, phone).
    ref
        .read(sessionProvider.notifier)
        .update(
          (ref.read(sessionProvider) ?? user).copyWith(
            name: _name.text.trim(),
            email: email,
            phone: phone.isEmpty ? '' : Validators.cleanPhone(phone),
          ),
        );
    await ref.read(contactsProvider.notifier).replace(_contacts);
    if (!mounted) return;
    showProfileMessage(context, 'Saved');
    profileBack(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Column(
          children: [
            const BackTitle(title: 'Edit Profile & Details'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(21, 24, 21, 24),
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionHeading(
                        title: 'Personal information',
                        subtitle: 'Keep your details up to date.',
                      ),
                      const SizedBox(height: 16),
                      _Field(
                        label: 'Full Name',
                        icon: Icons.person_outline,
                        controller: _name,
                        hint: 'Your full name',
                        keyboard: TextInputType.name,
                        validator: Validators.fullName,
                      ),
                      _Field(
                        label: 'Email',
                        icon: Icons.mail_outline,
                        controller: _email,
                        hint: 'Enter your email address',
                        keyboard: TextInputType.emailAddress,
                        validator: (v) =>
                            (v == null ||
                                v.trim().isEmpty ||
                                Validators.isEmail(v))
                            ? null
                            : 'Enter a valid email address',
                      ),
                      _Field(
                        label: 'Phone Number',
                        icon: Icons.phone_outlined,
                        controller: _phone,
                        hint: 'Enter your phone number',
                        keyboard: TextInputType.phone,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? null
                            : Validators.phone(v),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Expanded(
                            child: SectionHeading(
                              title: 'Emergency Contacts',
                              subtitle: 'Alerted when you send an SOS.',
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (_contacts.length < ContactsRepository.maxContacts)
                            _AddChip(onTap: () => _editContact()),
                        ],
                      ),
                      const SizedBox(height: 14),
                      if (_contacts.isEmpty)
                        Text(
                          'No emergency contacts yet.',
                          style: pInter(12.5, color: AppColors.mutedInter),
                        ),
                      for (final (i, c) in _contacts.indexed)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _ContactRow(
                            contact: c,
                            onEdit: () => _editContact(i),
                          ),
                        ),
                      if (_contacts.length >= ContactsRepository.maxContacts)
                        Text(
                          'You can add up to '
                          '${ContactsRepository.maxContacts} contacts.',
                          style: pInter(11.5, color: AppColors.mutedInter),
                        ),
                      const SizedBox(height: 22),
                      SectionHeading(key: _helpKey, title: 'Help & Support'),
                      const SizedBox(height: 12),
                      ProfileCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        child: Column(
                          children: [
                            _SupportRow(
                              icon: Icons.phone_outlined,
                              text:
                                  'Support Helpline: '
                                  '${AppConstants.supportPhoneLabel}',
                              onTap: () => _open(
                                Uri(
                                  scheme: 'tel',
                                  path: AppConstants.supportPhone,
                                ),
                                'Could not open the phone dialer.',
                              ),
                            ),
                            _SupportRow(
                              icon: Icons.mail_outline,
                              text: 'Email: ${AppConstants.supportEmail}',
                              onTap: () => _open(
                                Uri(
                                  scheme: 'mailto',
                                  path: AppConstants.supportEmail,
                                  query: 'subject=KinSign AI support',
                                ),
                                'Could not open an email app.',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      SizedBox(
                        height: 53,
                        child: FilledButton(
                          onPressed: _save,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.terracotta,
                            foregroundColor: AppColors.brownDeep,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: Text(
                            'Save Changes',
                            style: pInter(15.5, weight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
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

OutlineInputBorder _border(Color color, [double width = 1]) =>
    OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: width),
    );

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.icon,
    required this.controller,
    required this.hint,
    required this.keyboard,
    required this.validator,
  });

  final String label;
  final IconData icon;
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboard;
  final FormFieldValidator<String> validator;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: pInter(12, weight: FontWeight.w600)),
          const SizedBox(height: 7),
          TextFormField(
            controller: controller,
            keyboardType: keyboard,
            validator: validator,
            style: pInter(14.5),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: pInter(14, color: AppColors.mutedInter),
              prefixIcon: Icon(icon, size: 19, color: AppColors.phoneIcon),
              filled: true,
              fillColor: AppColors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              enabledBorder: _border(AppColors.cardBorder),
              focusedBorder: _border(AppColors.terracotta, 1.5),
              errorBorder: _border(AppColors.sosRedDark),
              focusedErrorBorder: _border(AppColors.sosRedDark, 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddChip extends StatelessWidget {
  const _AddChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      label: 'Add New Contact',
      excludeSemantics: true,
      child: Material(
        color: AppColors.editBg,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.add, size: 15, color: AppColors.editText),
                const SizedBox(width: 4),
                Text(
                  'Add New Contact',
                  style: pInter(
                    12,
                    weight: FontWeight.w600,
                    color: AppColors.editText,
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

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.contact, required this.onEdit});

  final Guardian contact;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return ProfileCard(
      padding: const EdgeInsets.fromLTRB(10, 7, 4, 7),
      radius: 16,
      child: Row(
        children: [
          const IconTile(icon: Icons.person_outline),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contact.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: pInter(13.5, weight: FontWeight.w600),
                ),
                Text(
                  contact.phone,
                  style: pInter(12.5, color: AppColors.mutedInter),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Edit ${contact.name}',
            onPressed: onEdit,
            icon: const Icon(
              Icons.edit_outlined,
              size: 19,
              color: AppColors.phoneIcon,
            ),
          ),
        ],
      ),
    );
  }
}

class _SupportRow extends StatelessWidget {
  const _SupportRow({
    required this.icon,
    required this.text,
    required this.onTap,
  });

  final IconData icon;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      label: text,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 30),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Icon(icon, size: 18, color: AppColors.phoneIcon),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: pInter(13, color: AppColors.brownInter),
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
