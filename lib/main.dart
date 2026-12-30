import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'features/profile_settings/presentation/providers/profile_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase reads its Android configuration from
  // android/app/google-services.json, which is git-ignored (see .gitignore),
  // so each developer places their own copy there before running the app.
  await Firebase.initializeApp();

  // App Settings (12) are loaded before the first frame, so text size and
  // dark mode apply from the start.
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const KinSignApp(),
    ),
  );
}
