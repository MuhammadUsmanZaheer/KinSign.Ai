import 'package:flutter/material.dart';

import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/ks_screen.dart';

/// Placeholder for 08 Dashboard (Flow 2). Replace when Flow 2 is built.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return KsScreen(
      child: Center(
        child: Text('Dashboard (Flow 2)', style: AppText.inter(20)),
      ),
    );
  }
}
