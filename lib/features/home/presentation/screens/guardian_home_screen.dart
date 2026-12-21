import 'package:flutter/material.dart';

import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/ks_screen.dart';

/// Placeholder for 28 Guardian Home (Flow 4). Replace when Flow 4 is built.
class GuardianHomeScreen extends StatelessWidget {
  const GuardianHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return KsScreen(
      child: Center(
        child: Text('Guardian Home (Flow 4)', style: AppText.inter(20)),
      ),
    );
  }
}
