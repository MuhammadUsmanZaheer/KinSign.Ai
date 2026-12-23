import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/validators.dart';
import '../../domain/app_user.dart';
import '../../domain/user_role.dart';

/// The signed-in user, or null after Log Out.
///
/// TODO(auth): back this with Firebase Auth + users/{uid}. Until then it
/// starts signed in as the demo user, and Flow 1 sign-up / Select Role
/// update it in memory.
final sessionProvider = NotifierProvider<SessionNotifier, AppUser?>(
  SessionNotifier.new,
);

class SessionNotifier extends Notifier<AppUser?> {
  static const AppUser demo = AppUser(
    id: 'misbah',
    name: 'Misbah Hamid',
    role: UserRole.deaf,
  );

  int _nextId = 1;

  @override
  AppUser? build() => demo;

  /// 06 Create Account. [id] is the email or phone they typed.
  void signUp({required String name, required String id}) {
    final email = Validators.isEmail(id) ? id.trim() : '';
    state = AppUser(
      id: 'user-${_nextId++}',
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

  void update(AppUser user) => state = user;

  void signOut() => state = null;
}
