import 'package:flutter/foundation.dart';
import 'package:streak_book/data/auth_error.dart';
import 'package:streak_book/data/auth_repository.dart';
import 'package:streak_book/ui/sign_in/sign_in_ui_state.dart';

class SignInViewModel extends ChangeNotifier {
  final AuthRepository _authRepository;

  SignInViewModel(this._authRepository);

  SignInUiState _state = const SignInUiState();
  SignInUiState get state => _state;
  static final _emailShape = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  Future<bool> onSignIn(String email, String password) =>
      _submit(email, password, createAccount: false);
  Future<bool> onSignUp(String email, String password) =>
      _submit(email, password, createAccount: true);

  Future<bool> _submit(
    String rawEmail,
    String password, {
    required bool createAccount,
  }) async {
    if (_state.isLoading) return false;
    final email = rawEmail.trim();
    final problem = _validate(email, password);
    if (problem != null) {
      _state = SignInUiState(errorMessage: problem);
      notifyListeners();
      return false;
    }
    _state = const SignInUiState(isLoading: true);
    notifyListeners();
    try {
      if (createAccount) {
        await _authRepository.signUp(email, password);
      } else {
        await _authRepository.signIn(email, password);
      }
      _state = const SignInUiState();
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _state = SignInUiState(errorMessage: _messageFor(e.error));
      notifyListeners();
      return false;
    }
  }

  void onTextChanged() {
    if (_state.errorMessage != null) {
      _state = const SignInUiState();
      notifyListeners();
    }
  }

  String? _validate(String email, String password) {
    if (email.isEmpty) return "Enter your email";
    if (!_emailShape.hasMatch(email)) return "Enter a valid email";
    if (password.isEmpty) return "Enter your password";

    return null;
  }

  String _messageFor(AuthError error) => switch (error) {
    AuthError.wrongCredentials => 'Email or password is incorrect',
    AuthError.emailAlreadyUsed => 'An account already exists with this email',
    AuthError.weakPassword => 'Password is too weak',
    AuthError.noInternet => 'No internet connection',
    AuthError.unknown => 'Something went wrong. Try again',
  };
}
