import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/preferences.dart';
import '../../../../core/utils/validators.dart';
import '../../data/session_store.dart';
import '../../domain/app_user.dart';
import '../../domain/user_role.dart';

/// The signed-in user, or null when nobody is signed in.
///
/// On the phone it is saved (see [SessionStore]) on every change and loaded
/// at start, so the user stays signed in until Log Out or the app is
/// deleted. Without phone storage (tests) it starts as the demo user.
///
/// TODO(auth): back this with Firebase Auth + users/{uid}.
final sessionProvider = NotifierProvider<SessionNotifier, AppUser?>(
  SessionNotifier.new,
);

class SessionNotifier extends Notifier<AppUser?> {
  static const AppUser demo = AppUser(
    id: 'misbah',
    name: 'Misbah Hamid',
    role: UserRole.deaf,
  );

  SessionStore? get _store {
    final prefs = ref.read(sharedPreferencesProvider);
    return prefs == null ? null : SessionStore(prefs);
  }

  /// True when a signed-in user was loaded from the phone at start.
  bool restored = false;

  @override
  AppUser? build() {
    final store = _store;
    if (store == null) return demo;
    final saved = store.load();
    restored = saved != null;
    return saved;
  }

  @override
  set state(AppUser? value) {
    super.state = value;
    _store?.save(value);
  }

  /// 06 Create Account. [id] is the email or phone they typed.
  void signUp({required String name, required String id}) {
    final email = Validators.isEmail(id) ? id.trim() : '';
    state = AppUser(
      id: 'user-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      role: UserRole.deaf,
      email: email,
      phone: email.isEmpty ? Validators.cleanPhone(id) : '',
    );
  }

  /// 07 Select Role.
  void setRole(UserRole role) => state = (state ?? demo).copyWith(role: role);

  /// 05 Sign In. Without a backend, signing in restores the demo user.
  void signIn(String id) => state ??= demo;

  /// "Skip" on Flow 1 screens: carry on as the demo user.
  void skip() => state ??= demo;

  void update(AppUser user) => state = user;

  void signOut() => state = null;
}
