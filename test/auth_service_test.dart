import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:test123/services/auth_service.dart';

void main() {
  group('authErrorMessage', () {
    test('maps common Firebase error codes', () {
      expect(
        authErrorMessage(FirebaseAuthException(code: 'email-already-in-use')),
        contains('already exists'),
      );
      expect(
        authErrorMessage(FirebaseAuthException(code: 'wrong-password')),
        contains('wrong'),
      );
      expect(
        authErrorMessage(FirebaseAuthException(code: 'network-request-failed')),
        contains('network'),
      );
      expect(
        authErrorMessage(FirebaseAuthException(code: 'unknown-code')),
        contains('Something went wrong'),
      );
    });
  });
}
