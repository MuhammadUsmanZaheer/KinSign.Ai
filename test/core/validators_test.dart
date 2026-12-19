import 'package:flutter_test/flutter_test.dart';
import 'package:kinsign_ai/core/utils/validators.dart';

void main() {
  group('Validators.emailOrPhone', () {
    test('accepts emails and Pakistani mobile numbers', () {
      expect(Validators.emailOrPhone('misbah@example.com'), isNull);
      expect(Validators.emailOrPhone('03001234567'), isNull);
      expect(Validators.emailOrPhone('+92 300 1234567'), isNull);
      expect(Validators.emailOrPhone('0300-1234567'), isNull);
    });

    test('rejects empty and invalid input', () {
      expect(Validators.emailOrPhone(''), isNotNull);
      expect(Validators.emailOrPhone('misbah@'), isNotNull);
      expect(Validators.emailOrPhone('12345'), isNotNull);
    });
  });

  test('password needs at least 8 characters', () {
    expect(Validators.password('short'), isNotNull);
    expect(Validators.password('longenough'), isNull);
  });

  test('phone validator', () {
    expect(Validators.phone('03001234567'), isNull);
    expect(Validators.phone('+923001234567'), isNull);
    expect(Validators.phone('0300'), isNotNull);
  });
}
