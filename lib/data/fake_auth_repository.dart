import 'package:streak_book/data/auth_error.dart';
import 'package:streak_book/data/auth_repository.dart';
import 'package:streak_book/models/user.dart';

class FakeAuthRepository implements AuthRepository {
  final Map<String, String> _accounts = {};
  User? _signedIn;
  int _nextId = 1;
  final Map<String, User> _users = {};
  AuthError? failWith;

  @override
  User? currentUser() => _signedIn;

  @override
  Future<User> signIn(String email, String password) async {
    final error = failWith;

    if (error != null) throw AuthException(error: error);

    if (!_accounts.containsKey(email) || _accounts[email] != password) {
      throw AuthException(error: AuthError.wrongCredentials);
    }

    final user = _users[email]!;
    _signedIn = user;

    return user;
  }

  @override
  Future<User> signUp(String email, String password) async{
    final error = failWith;

    if (error != null) throw AuthException(error: error);

    if (password.length < 6) throw AuthException(error: AuthError.weakPassword);
    if (_accounts.containsKey(email)) {
      throw AuthException(error: AuthError.emailAlreadyUsed);
    }

    final user = User(id: 'user-$_nextId', email: email);
    _nextId++;
    _users[email] = user;
    _accounts[email] = password;
    _signedIn = user;

    return user;
  }

  @override
  Future<void> signOut() async {
    _signedIn = null;
  }
}
