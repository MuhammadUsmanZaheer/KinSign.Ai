import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The phone's key-value storage, opened in main() before the first frame.
/// Null in tests that don't provide one: nothing is then saved.
final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);
