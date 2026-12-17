import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:streak_book/di/providers.dart';
import 'package:streak_book/ui/sign_in/sign_in_view_model.dart';

class SignInScreen extends ConsumerStatefulWidget {
  final VoidCallback onSignedIn;

  const SignInScreen({super.key, required this.onSignedIn});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  late final SignInViewModel _viewModel;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel = SignInViewModel(ref.read(authRepositoryProvider));
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final state = _viewModel.state;

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: .center,
              children: [
                Text(
                  'StreakBook',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: .next,
                  autofillHints: const [AutofillHints.email],
                  onChanged: (_) => _viewModel.onTextChanged(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passwordController,
                  decoration: const InputDecoration(labelText: 'Password'),
                  obscureText: true,
                  textInputAction: .done,
                  autofillHints: const [AutofillHints.password],
                  onChanged: (_) => _viewModel.onTextChanged(),
                ),

                if (state.errorMessage != null)
                  Text(
                    state.errorMessage!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: state.isLoading
                      ? null
                      : () async {
                          final ok = await _viewModel.onSignIn(
                            _emailController.text,
                            _passwordController.text,
                          );
                          if (!mounted) return;
                          if (ok) widget.onSignedIn();
                        },
                  child: state.isLoading
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text('Sign in'),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: state.isLoading
                      ? null
                      : () async {
                          final ok = await _viewModel.onSignUp(
                            _emailController.text,
                            _passwordController.text,
                          );
                          if (!mounted) return;
                          if (ok) widget.onSignedIn();
                        },
                  child: Text('Create account'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
