import 'package:flutter/material.dart';

import '../../../../shared/widgets/ks_placeholder_screen.dart';

/// Emergency SOS. Placeholder until Flow 4.
class SosScreen extends StatelessWidget {
  const SosScreen({super.key});

  @override
  Widget build(BuildContext context) => const KsPlaceholderScreen(
    title: 'Emergency SOS',
    message:
        'Sending a quick alert to your saved guardians is coming in Flow 4.',
    icon: Icons.sos_outlined,
    showBack: true,
  );
}
