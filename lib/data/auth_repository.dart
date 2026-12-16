import 'package:streak_book/models/user.dart';

abstract class AuthRepository {
  User? currentUser();
  Future<User> signIn(String email, String password);
  Future<User> signUp(String email, String password);
  Future<void> signOut();
}
