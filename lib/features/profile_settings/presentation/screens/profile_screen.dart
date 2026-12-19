import 'package:flutter/material.dart';

import '../../../../shared/widgets/ks_placeholder_screen.dart';

/// Profile tab. Placeholder until Flow 5 (profile and settings).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => const KsPlaceholderScreen(
    title: 'Profile',
    message: 'Your profile and settings are coming in Flow 5.',
    icon: Icons.person_outline,
  );
}
