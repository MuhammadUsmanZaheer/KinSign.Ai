/// The role a user picks on 07 Select Role.
enum UserRole {
  deaf,
  mute,
  guardian;

  /// Deaf and Mute users get the communication app; guardians get the
  /// guardian app.
  bool get isGuardian => this == UserRole.guardian;

  /// Shown under the name on 09 Profile.
  String get label => switch (this) {
    deaf => 'Deaf User',
    mute => 'Mute User',
    guardian => 'Guardian',
  };
}
