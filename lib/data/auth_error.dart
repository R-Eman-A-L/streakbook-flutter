enum AuthError {
  wrongCredentials,
  emailAlreadyUsed,
  weakPassword,
  noInternet,
  unknown,
}

class AuthException implements Exception {
  final AuthError error;

  const AuthException({required this.error});
}
