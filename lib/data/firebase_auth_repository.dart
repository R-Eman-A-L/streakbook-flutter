import 'package:firebase_auth/firebase_auth.dart' hide User;
import 'package:streak_book/data/auth_error.dart';
import 'package:streak_book/data/auth_repository.dart';
import 'package:streak_book/models/user.dart';

class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _auth;

  const FirebaseAuthRepository({required this._auth});

  @override
  User? currentUser() {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return null;

    return User(id: currentUser.uid, email: currentUser.email);
  }

  @override
  Future<User> signIn(String email, String password) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final firebaseUser = result.user;
      if (firebaseUser == null) {
        throw const AuthException(error: AuthError.unknown);
      }
      return User(id: firebaseUser.uid, email: firebaseUser.email);
    } on FirebaseAuthException catch (e) {
      throw AuthException(error: _errorFor(e.code));
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<User> signUp(String email, String password) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final firebaseUser = result.user;
      if (firebaseUser == null) {
        throw const AuthException(error: AuthError.unknown);
      }
      return User(id: firebaseUser.uid, email: firebaseUser.email);
    } on FirebaseAuthException catch (e) {
      throw AuthException(error: _errorFor(e.code));
    }
  }

  AuthError _errorFor(String code) => switch (code) {
    'invalid-credential' ||
    'user-not-found' ||
    'wrong-password' ||
    'invalid-email' => AuthError.wrongCredentials,
    'email-already-in-use' => AuthError.emailAlreadyUsed,
    'weak-password' => AuthError.weakPassword,
    'network-request-failed' => AuthError.noInternet,
    _ => AuthError.unknown,
  };
}
