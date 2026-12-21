import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/ks_button.dart';
import '../../../contacts/domain/contacts_repository.dart';
import '../../../contacts/domain/guardian.dart';
import '../../data/device_sos_services.dart';
import '../../domain/sos_settings.dart';
import '../providers/sos_providers.dart';
import '../widgets/sos_widgets.dart';

/// 17 Emergency SOS Settings: alert switches, Guardian PIN, emergency
/// contacts (max 3) and emergency numbers. Save -> back to the previous
/// screen. Changes are kept on this screen until Save.
class SosSettingsScreen extends ConsumerStatefulWidget {
  const SosSettingsScreen({super.key});

  @override
  ConsumerState<SosSettingsScreen> createState() => _SosSettingsScreenState();
}

class _SosSettingsScreenState extends ConsumerState<SosSettingsScreen> {
  late SosSettings _settings = ref.read(sosSettingsProvider);
  late List<Guardian> _contacts = [...ref.read(contactsProvider)];
  final _pin = TextEditingController();
  final _pinKey = GlobalKey();
  String? _pinError;
  bool _hasPin = false;

  @override
  void initState() {
    super.initState();
    ref.read(pinStoreProvider).hasPin().then((has) {
      if (mounted) setState(() => _hasPin = has);
    });
  }

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  TextStyle _inter(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.brownInter,
    double? height,
    double? letterSpacing,
  }) => AppText.inter(
    size,
    weight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );

  Future<void> _save() async {
    final pin = _pin.text;
    final error = pin.isEmpty && _hasPin ? null : Validators.pin(pin);
    setState(() => _pinError = error);
    if (error != null) {
      // Bring the PIN card (and its error) into view.
      final pinContext = _pinKey.currentContext;
      if (pinContext != null) {
        await Scrollable.ensureVisible(
          pinContext,
          duration: const Duration(milliseconds: 300),
          alignment: 0.3,
        );
      }
      return;
    }
    if (pin.isNotEmpty) await ref.read(pinStoreProvider).save(pin);
    ref.read(sosSettingsProvider.notifier).save(_settings);
    await ref.read(contactsProvider.notifier).replace(_contacts);
    if (!mounted) return;
    showSosMessage(context, 'SOS settings saved.');
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.dashboard);
    }
  }

  Future<void> _editContact([int? index]) async {
    final result = await showModalBottomSheet<_ContactEdit>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      builder: (context) =>
          _ContactSheet(initial: index == null ? null : _contacts[index]),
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
      _contacts = [..._contacts];
    });
  }

  Future<void> _editNumber(int index) async {
    final number = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      builder: (context) => _NumberSheet(initial: _settings.numbers[index]),
    );
    if (number == null) return;
    setState(() {
      final numbers = [..._settings.numbers];
      numbers[index] = numbers[index].withNumber(number);
      _settings = _settings.copyWith(numbers: numbers);
    });
  }

  @override
  Widget build(BuildContext context) {
    final label = _inter(12.5, weight: FontWeight.w500);
    final sectionLabel = _inter(
      12.5,
      weight: FontWeight.w600,
      color: AppColors.mutedInter,
    );
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(25, 0, 25, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 4),
              Row(
                children: [
                  Transform.translate(
                    offset: const Offset(-12, 0),
                    child: IconButton(
                      tooltip: 'Back',
                      onPressed: () => context.canPop()
                          ? context.pop()
                          : context.go(AppRoutes.sos),
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        size: 20,
                        color: AppColors.brownDeep,
                      ),
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(-10, 0),
                    child: Text(
                      AppConstants.appName,
                      style: _inter(
                        15.5,
                        weight: FontWeight.w500,
                        color: AppColors.brownDeep,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    height: 26,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.avatarBg,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.gpp_good_outlined,
                          size: 13,
                          color: AppColors.outlineAccent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'SAFETY',
                          style: _inter(
                            9.5,
                            weight: FontWeight.w700,
                            color: AppColors.outlineAccent,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Semantics(
                header: true,
                child: Text(
                  'Emergency SOS Settings',
                  style: _inter(
                    24,
                    weight: FontWeight.w700,
                    color: AppColors.brownDeep,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(right: 90),
                child: Text(
                  'Configure your emergency alerts and guardian app '
                  'integration.',
                  style: _inter(
                    13.5,
                    color: AppColors.mutedInter,
                    height: 1.48,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              _Card(
                padding: const EdgeInsets.fromLTRB(19, 22, 19, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 80),
                      child: Text(
                        'Configure emergency actions when you swipe SOS:',
                        style: _inter(
                          14.5,
                          weight: FontWeight.w600,
                          color: AppColors.brownDeep,
                          height: 1.45,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _ToggleRow(
                      label: 'Send SOS Alert to Contacts',
                      style: label,
                      value: _settings.sendToContacts,
                      onColor: AppColors.toggleOn,
                      onChanged: (v) => setState(
                        () => _settings = _settings.copyWith(sendToContacts: v),
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.lineLight),
                    _ToggleRow(
                      label: 'Show emergency numbers on the SOS screen',
                      style: label,
                      value: _settings.showEmergencyNumbers,
                      onColor: AppColors.toggleBlue,
                      onChanged: (v) => setState(
                        () => _settings = _settings.copyWith(
                          showEmergencyNumbers: v,
                        ),
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.lineLight),
                    _ToggleRow(
                      label: 'Activate KinSign AI Guardian App',
                      sublabel: 'Off: guardians get an SMS only',
                      style: label,
                      value: _settings.guardianApp,
                      onColor: AppColors.toggleOn,
                      onChanged: (v) => setState(
                        () => _settings = _settings.copyWith(guardianApp: v),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _Card(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Set Guardian PIN:',
                      style: _inter(
                        15,
                        weight: FontWeight.w600,
                        color: AppColors.brownDeep,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      key: _pinKey,
                      controller: _pin,
                      obscureText: true,
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: _inter(17, letterSpacing: 8),
                      onChanged: (_) {
                        if (_pinError != null) setState(() => _pinError = null);
                      },
                      decoration: InputDecoration(
                        hintText: _hasPin ? '• • • •  (saved)' : 'X X X X',
                        hintStyle: _inter(
                          15.5,
                          color: AppColors.brownDeep,
                          letterSpacing: 0,
                        ),
                        counterText: '',
                        errorText: _pinError,
                        filled: true,
                        fillColor: AppColors.inputFill,
                        contentPadding: const EdgeInsets.fromLTRB(
                          14,
                          14,
                          8,
                          14,
                        ),
                        suffixIcon: const Icon(
                          Icons.dialpad,
                          color: AppColors.mutedInter,
                        ),
                        border: _border(AppColors.inputBorder),
                        enabledBorder: _border(AppColors.inputBorder),
                        focusedBorder: _border(AppColors.outlineBorder),
                        errorBorder: _border(AppColors.sosRedDark),
                        focusedErrorBorder: _border(AppColors.sosRedDark),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '4 digits. You need it to stop an active SOS, so '
                      'nobody else can switch it off.',
                      style: _inter(11.5, color: AppColors.mutedInter),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _CheckRow(
                value: _settings.offerDialer,
                label: 'Open the dialer for 1122 after an SOS (you press Call)',
                style: _inter(13),
                onChanged: (v) => setState(
                  () => _settings = _settings.copyWith(offerDialer: v),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 45,
                child: OutlinedButton(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    backgroundColor: AppColors.cream,
                    builder: (context) => const _ConnectionsSheet(),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.outlineAccent,
                    side: const BorderSide(color: AppColors.outlineBorder),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: FittedBox(
                    child: Text(
                      'CONFIGURE SERVICE CONNECTIONS',
                      style: _inter(
                        11,
                        weight: FontWeight.w700,
                        color: AppColors.outlineAccent,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Emergency contacts (${_contacts.length} of '
                '${ContactsRepository.maxContacts})',
                style: sectionLabel,
              ),
              const SizedBox(height: 6),
              if (_contacts.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Text(
                    'No contacts yet. Add someone who should get your SOS.',
                    style: _inter(13, color: AppColors.sosRedDark),
                  ),
                ),
              for (final (i, c) in _contacts.indexed)
                _ListRow(
                  icon: Icons.person_outline,
                  text: '${c.name} - ${c.phone}',
                  style: _inter(13.5),
                  onEdit: () => _editContact(i),
                  editLabel: 'Edit ${c.name}',
                ),
              if (_contacts.length < ContactsRepository.maxContacts)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => _editContact(),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add contact'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.editText,
                      textStyle: _inter(13.5, weight: FontWeight.w600),
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              Text('Saved emergency numbers', style: sectionLabel),
              const SizedBox(height: 6),
              for (final (i, n) in _settings.numbers.indexed)
                _ListRow(
                  icon: Icons.call_outlined,
                  iconTooltip: 'Call ${n.label} (opens the dialer)',
                  onIcon: () => ref.read(dialerProvider).dial(n.number),
                  text: '${n.label} - ${n.number}',
                  style: _inter(13.5),
                  onEdit: () => _editNumber(i),
                  editLabel: 'Edit ${n.label}',
                ),
              const SizedBox(height: 12),
              KsButton(
                label: 'Save SOS Settings & Continue',
                onPressed: _save,
                color: AppColors.terracotta,
                height: 49,
                radius: 16,
                textStyle: _inter(
                  15,
                  weight: FontWeight.w500,
                  color: AppColors.brownDeep,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

OutlineInputBorder _border(Color color) => OutlineInputBorder(
  borderRadius: BorderRadius.circular(14),
  borderSide: BorderSide(color: color),
);

class _Card extends StatelessWidget {
  const _Card({required this.child, required this.padding});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: AppColors.fieldFill,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.cardBorder, width: 1.2),
    ),
    child: child,
  );
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.style,
    required this.value,
    required this.onColor,
    required this.onChanged,
    this.sublabel,
  });

  final String label;
  final String? sublabel;
  final TextStyle style;
  final bool value;
  final Color onColor;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: style),
                      if (sublabel != null)
                        Text(
                          sublabel!,
                          style: style.copyWith(
                            fontSize: 11,
                            color: AppColors.mutedInter,
                            fontWeight: FontWeight.w400,
                          ),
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
                      color: value ? onColor : AppColors.toggleOff,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        color: Colors.white,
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

class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.value,
    required this.label,
    required this.style,
    required this.onChanged,
  });

  final bool value;
  final String label;
  final TextStyle style;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              Semantics(
                checked: value,
                child: Container(
                  width: 21,
                  height: 21,
                  decoration: BoxDecoration(
                    color: value ? AppColors.checkboxFill : Colors.white,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: value
                          ? AppColors.checkboxFill
                          : AppColors.checkboxBorder,
                      width: 1.3,
                    ),
                  ),
                  child: value
                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                      : null,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(child: Text(label, style: style)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ListRow extends StatelessWidget {
  const _ListRow({
    required this.icon,
    required this.text,
    required this.style,
    required this.onEdit,
    required this.editLabel,
    this.onIcon,
    this.iconTooltip,
  });

  final IconData icon;
  final String text;
  final TextStyle style;
  final VoidCallback onEdit;
  final String editLabel;
  final VoidCallback? onIcon;
  final String? iconTooltip;

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon, size: 20, color: AppColors.phoneIcon);
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.fromLTRB(4, 3, 6, 3),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder, width: 1.2),
        ),
        child: Row(
          children: [
            if (onIcon != null)
              IconButton(
                tooltip: iconTooltip,
                onPressed: onIcon,
                icon: iconWidget,
              )
            else
              SizedBox(width: 48, child: iconWidget),
            Expanded(
              child: Text(
                text,
                style: style,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            Semantics(
              button: true,
              label: editLabel,
              excludeSemantics: true,
              child: TextButton(
                onPressed: onEdit,
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.editBg,
                  foregroundColor: AppColors.editText,
                  minimumSize: const Size(51, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                  textStyle: AppText.inter(12.5, weight: FontWeight.w500),
                ),
                child: const Text('Edit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactEdit {
  const _ContactEdit.save(this.guardian) : remove = false;
  const _ContactEdit.remove() : guardian = null, remove = true;

  final Guardian? guardian;
  final bool remove;
}

class _ContactSheet extends StatefulWidget {
  const _ContactSheet({this.initial});

  final Guardian? initial;

  @override
  State<_ContactSheet> createState() => _ContactSheetState();
}

class _ContactSheetState extends State<_ContactSheet> {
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
      _ContactEdit.save(
        Guardian(
          name: _name.text.trim(),
          phone: Validators.cleanPhone(_phone.text),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _Sheet(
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
          : () => Navigator.pop(context, const _ContactEdit.remove()),
    );
  }
}

class _NumberSheet extends StatefulWidget {
  const _NumberSheet({required this.initial});

  final EmergencyNumber initial;

  @override
  State<_NumberSheet> createState() => _NumberSheetState();
}

class _NumberSheetState extends State<_NumberSheet> {
  final _form = GlobalKey<FormState>();
  late final _number = TextEditingController(text: widget.initial.number);

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState!.validate()) {
      Navigator.pop(context, _number.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return _Sheet(
      title: 'Edit ${widget.initial.label}',
      formKey: _form,
      fields: [
        TextFormField(
          controller: _number,
          autofocus: true,
          keyboardType: TextInputType.phone,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(labelText: 'Number'),
          validator: (v) => RegExp(r'^\d{2,15}$').hasMatch(v ?? '')
              ? null
              : 'Enter 2 to 15 digits',
          onFieldSubmitted: (_) => _submit(),
        ),
      ],
      onSave: _submit,
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({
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

/// What "CONFIGURE SERVICE CONNECTIONS" shows: the state of each service.
class _ConnectionsSheet extends ConsumerWidget {
  const _ConnectionsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = ref.watch(locationAccessProvider).value;
    Widget row(IconData icon, String title, String status, [Widget? action]) =>
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon, color: AppColors.phoneIcon),
          title: Text(
            title,
            style: AppText.inter(14.5, weight: FontWeight.w600),
          ),
          subtitle: Text(status, style: AppText.inter(12.5)),
          trailing: action,
        );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Service connections',
              style: AppText.inter(19, weight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            row(
              Icons.location_on_outlined,
              'Location',
              access == null
                  ? 'Checking…'
                  : access.isGranted
                  ? 'Allowed. Shared only during an SOS.'
                  : access.problem,
              access == null || access.isGranted
                  ? null
                  : TextButton(
                      onPressed: () => askForLocation(context, ref),
                      child: const Text('Allow'),
                    ),
            ),
            row(
              Icons.notifications_none,
              'Notifications',
              'Needed on a guardian’s phone to receive alerts.',
              TextButton(
                onPressed: () => ref
                    .read(notificationServiceProvider)
                    .registerDevice(ref.read(currentUserProvider).id),
                child: const Text('Allow'),
              ),
            ),
            row(
              Icons.cloud_outlined,
              'Alert server (push + SMS backup)',
              SosConfig.hasBackend
                  ? 'Connected to ${SosConfig.backendUrl}'
                  : 'Demo mode: alerts are simulated on this phone.',
            ),
          ],
        ),
      ),
    );
  }
}
