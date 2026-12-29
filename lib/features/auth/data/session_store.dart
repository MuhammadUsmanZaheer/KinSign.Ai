import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_user.dart';
import '../domain/user_role.dart';

/// Keeps the signed-in user on the phone, so the app stays signed in after
/// it is closed or Android stops it. Cleared on Log Out; deleting the app
/// deletes it too.
///
/// TODO(auth): with Firebase Auth, keep only the uid here (Firebase keeps
/// its own sign-in) and load the profile from users/{uid}.
class SessionStore {
  SessionStore(this._prefs);

  final SharedPreferences _prefs;

  static const _p = 'session.';

  AppUser? load() {
    final id = _prefs.getString('${_p}id');
    final name = _prefs.getString('${_p}name');
    if (id == null || name == null) return null;
    final role = UserRole.values
        .where((r) => r.name == _prefs.getString('${_p}role'))
        .firstOrNull;
    return AppUser(
      id: id,
      name: name,
      role: role ?? UserRole.deaf,
      email: _prefs.getString('${_p}email') ?? '',
      phone: _prefs.getString('${_p}phone') ?? '',
      photoPath: _prefs.getString('${_p}photoPath'),
    );
  }

  Future<void> save(AppUser? user) async {
    if (user == null) {
      for (final k in ['id', 'name', 'role', 'email', 'phone', 'photoPath']) {
        await _prefs.remove('$_p$k');
      }
      return;
    }
    await _prefs.setString('${_p}id', user.id);
    await _prefs.setString('${_p}name', user.name);
    await _prefs.setString('${_p}role', user.role.name);
    await _prefs.setString('${_p}email', user.email);
    await _prefs.setString('${_p}phone', user.phone);
    final photo = user.photoPath;
    if (photo == null) {
      await _prefs.remove('${_p}photoPath');
    } else {
      await _prefs.setString('${_p}photoPath', photo);
    }
  }
}
