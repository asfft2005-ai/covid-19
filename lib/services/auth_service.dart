import 'package:firebase_auth/firebase_auth.dart';

/// A user-facing authentication error with a readable message.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Single wrapper around Firebase Authentication for sign up, login and logout.
class AuthService {
  AuthService({this.auth});

  final FirebaseAuth? auth;

  FirebaseAuth get _firebaseAuth => auth ?? FirebaseAuth.instance;

  User? get currentUser => _firebaseAuth.currentUser;

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthException(authErrorMessage(error));
    }
  }

  Future<void> register({
    required String email,
    required String password,
  }) async {
    try {
      await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthException(authErrorMessage(error));
    }
  }

  Future<void> signOut() => _firebaseAuth.signOut();
}

/// Maps Firebase Authentication error codes to short messages.
String authErrorMessage(FirebaseAuthException error) {
  switch (error.code) {
    case 'email-already-in-use':
      return 'An account already exists for this email.';
    case 'invalid-email':
      return 'The email address is not valid.';
    case 'weak-password':
      return 'The password is too weak. Use at least 6 characters.';
    case 'user-disabled':
      return 'This account has been disabled.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return 'Email or password is wrong.';
    case 'too-many-requests':
      return 'Too many attempts. Try again later.';
    case 'network-request-failed':
      return 'No network connection. Check your internet and try again.';
    default:
      return 'Something went wrong. Try again.';
  }
}
