import 'package:flutter/material.dart';

import '../../../../shared/widgets/ks_placeholder_screen.dart';

/// Learn tab. Placeholder until Flow 3 (lessons and quizzes).
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) => const KsPlaceholderScreen(
    title: 'Learn PSL',
    message: 'Video lessons and practice quizzes are coming in Flow 3.',
    icon: Icons.school_outlined,
  );
}
