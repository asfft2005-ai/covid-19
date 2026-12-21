import 'package:flutter_test/flutter_test.dart';
import 'package:test123/utils/validators.dart';

void main() {
  group('validateEmail', () {
    test('rejects empty input', () {
      expect(validateEmail(''), isNotNull);
      expect(validateEmail(null), isNotNull);
    });

    test('rejects malformed addresses', () {
      expect(validateEmail('not-an-email'), isNotNull);
      expect(validateEmail('user@domain'), isNotNull);
    });

    test('accepts a valid address', () {
      expect(validateEmail('user@example.com'), isNull);
      expect(validateEmail(' user@example.com '), isNull);
    });
  });

  group('validatePassword', () {
    test('rejects empty and short passwords', () {
      expect(validatePassword(''), isNotNull);
      expect(validatePassword('12345'), isNotNull);
    });

    test('accepts passwords with 6 or more characters', () {
      expect(validatePassword('123456'), isNull);
    });
  });

  group('validateConfirmPassword', () {
    test('rejects empty and mismatched values', () {
      expect(validateConfirmPassword('', 'secret1'), isNotNull);
      expect(validateConfirmPassword('secret2', 'secret1'), isNotNull);
    });

    test('accepts a matching password', () {
      expect(validateConfirmPassword('secret1', 'secret1'), isNull);
    });
  });
}
