import 'user_role.dart';

/// The signed-in user.
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.role,
    this.email = '',
    this.phone = '',
    this.photoPath,
  });

  final String id;
  final String name;
  final UserRole role;
  final String email;
  final String phone;

  /// Local file picked on 09 / 11. Null = the demo photo or initials.
  final String? photoPath;

  String get firstName => name.trim().split(' ').first;

  AppUser copyWith({
    String? name,
    UserRole? role,
    String? email,
    String? phone,
    String? photoPath,
  }) => AppUser(
    id: id,
    name: name ?? this.name,
    role: role ?? this.role,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    photoPath: photoPath ?? this.photoPath,
  );
}
