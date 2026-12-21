import 'package:test123/services/auth_service.dart';

class FakeAuthService extends AuthService {
  int signOutCalls = 0;
  String? lastEmail;
  String? lastPassword;
  AuthException? errorToThrow;

  @override
  Future<void> signIn({required String email, required String password}) async {
    lastEmail = email;
    lastPassword = password;
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<void> register(
      {required String email, required String password}) async {
    lastEmail = email;
    lastPassword = password;
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
  }
}
