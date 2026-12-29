/// Form validators. Each returns an error message, or null when valid.
abstract final class Validators {
  static final RegExp _email = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  /// Pakistani mobile numbers: 03XXXXXXXXX or +923XXXXXXXXX (spaces/dashes ok).
  static final RegExp _phone = RegExp(r'^(\+92|0092|0)3\d{9}$');

  static bool isEmail(String value) => _email.hasMatch(value.trim());

  static bool isPhone(String value) =>
      _phone.hasMatch(value.replaceAll(RegExp(r'[\s-]'), ''));

  static String? required(String? value, {String field = 'This field'}) =>
      (value == null || value.trim().isEmpty) ? '$field is required' : null;

  static String? emailOrPhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter your email or phone number';
    }
    if (!isEmail(value) && !isPhone(value)) {
      return 'Enter a valid email or phone number';
    }
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Enter a phone number';
    return isPhone(value) ? null : 'Enter a valid phone number';
  }

  /// Emergency contacts (SOS Settings): exactly 03XXXXXXXXX or +923XXXXXXXXX.
  static final RegExp _contactPhone = RegExp(r'^(\+92|0)3\d{9}$');

  /// Removes spaces and dashes, e.g. "0300-123 4567" -> "03001234567".
  static String cleanPhone(String value) =>
      value.replaceAll(RegExp(r'[\s-]'), '');

  static String? contactPhone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Enter a phone number';
    return _contactPhone.hasMatch(cleanPhone(value))
        ? null
        : 'Use 03XXXXXXXXX or +923XXXXXXXXX';
  }

  /// Guardian PIN: exactly 4 digits.
  static String? pin(String? value) {
    if (value == null || value.isEmpty) return 'Enter a 4-digit PIN';
    return RegExp(r'^\d{4}$').hasMatch(value)
        ? null
        : 'The PIN must be 4 digits';
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Enter your password';
    if (value.length < 8) return 'Password must be at least 8 characters';
    return null;
  }

  static String? fullName(String? value) {
    if (value == null || value.trim().length < 2) return 'Enter your full name';
    return null;
  }
}
