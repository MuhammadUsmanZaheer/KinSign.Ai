import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/guardian.dart';

/// Result of [ContactSheet]: a saved contact, or "remove".
class ContactEdit {
  const ContactEdit.save(this.guardian) : remove = false;
  const ContactEdit.remove() : guardian = null, remove = true;

  final Guardian? guardian;
  final bool remove;
}

/// Add / edit one emergency contact (17 SOS Settings and 11 Edit Profile).
/// Phone: 03XXXXXXXXX or +923XXXXXXXXX.
class ContactSheet extends StatefulWidget {
  const ContactSheet({super.key, this.initial});

  final Guardian? initial;

  @override
  State<ContactSheet> createState() => _ContactSheetState();
}

class _ContactSheetState extends State<ContactSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _phone = TextEditingController(text: widget.initial?.phone);

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      ContactEdit.save(
        Guardian(
          name: _name.text.trim(),
          phone: Validators.cleanPhone(_phone.text),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return EditSheet(
      title: widget.initial == null ? 'Add contact' : 'Edit contact',
      formKey: _form,
      fields: [
        TextFormField(
          controller: _name,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Name'),
          validator: (v) => Validators.required(v, field: 'Name'),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Phone',
            hintText: '03XXXXXXXXX or +923XXXXXXXXX',
          ),
          validator: Validators.contactPhone,
          onFieldSubmitted: (_) => _submit(),
        ),
      ],
      onSave: _submit,
      onRemove: widget.initial == null
          ? null
          : () => Navigator.pop(context, const ContactEdit.remove()),
    );
  }
}

/// Bottom sheet with a title, form fields and Remove / Back / Done.
class EditSheet extends StatelessWidget {
  const EditSheet({
    super.key,
    required this.title,
    required this.formKey,
    required this.fields,
    required this.onSave,
    this.onRemove,
  });

  final String title;
  final GlobalKey<FormState> formKey;
  final List<Widget> fields;
  final VoidCallback onSave;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: AppText.inter(19, weight: FontWeight.w700)),
            const SizedBox(height: 12),
            ...fields,
            const SizedBox(height: 20),
            Row(
              children: [
                if (onRemove != null)
                  TextButton(
                    onPressed: onRemove,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.sosRedDark,
                    ),
                    child: const Text('Remove'),
                  ),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: onSave,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.terracotta,
                    foregroundColor: AppColors.brownDeep,
                  ),
                  child: const Text('Done'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

