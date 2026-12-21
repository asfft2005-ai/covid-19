/// Form validation helpers for the email/password authentication form.
final RegExp _emailPattern = RegExp(
  r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
);

String? validateEmail(String? value) {
  final String email = (value ?? '').trim();
  if (email.isEmpty) {
    return 'Enter your email address';
  }
  if (!_emailPattern.hasMatch(email)) {
    return 'Enter a valid email address';
  }
  return null;
}

String? validatePassword(String? value) {
  final String password = value ?? '';
  if (password.isEmpty) {
    return 'Enter your password';
  }
  if (password.length < 6) {
    return 'Password must be at least 6 characters';
  }
  return null;
}

String? validateConfirmPassword(String? value, String password) {
  if ((value ?? '').isEmpty) {
    return 'Confirm your password';
  }
  if (value != password) {
    return 'Passwords do not match';
  }
  return null;
}
