String initialsOf(String name) {
  final parts =
      name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '';
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return (parts.first[0] + parts.last[0]).toUpperCase();
}

enum SignUpError { nameEmpty, emailInvalid, passwordTooShort, termsNotAccepted }

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

SignUpError? validateSignUp({
  required String name,
  required String email,
  required String password,
  required bool acceptedTerms,
}) {
  if (name.trim().isEmpty) return SignUpError.nameEmpty;
  if (!_emailPattern.hasMatch(email.trim())) return SignUpError.emailInvalid;
  if (password.length < 6) return SignUpError.passwordTooShort;
  if (!acceptedTerms) return SignUpError.termsNotAccepted;
  return null;
}

String signUpErrorMessage(SignUpError e) => switch (e) {
      SignUpError.nameEmpty => 'Please enter your name.',
      SignUpError.emailInvalid => 'Please enter a valid email.',
      SignUpError.passwordTooShort => 'Password needs at least 6 characters.',
      SignUpError.termsNotAccepted =>
        'Please agree to the Terms and Privacy Policy.',
    };