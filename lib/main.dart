import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:streak_book/data/fake_auth_repository.dart';
import 'package:streak_book/data/saved_habit_repository.dart';
import 'package:streak_book/di/providers.dart';
import 'package:streak_book/firebase_options.dart';
import 'package:streak_book/ui/habit_detail/habit_detail_screen.dart';
import 'package:streak_book/ui/habit_list/habit_list_screen.dart';
import 'package:streak_book/ui/sign_in/sign_in_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final notebook = SharedPreferencesAsync();
  final habitsText = await notebook.getString('habits');
  final savedNextId = await notebook.getInt('nextId');

  final repository = SavedHabitRepository(notebook, habitsText, savedNextId);

  runApp(
    ProviderScope(
      overrides: [habitRepositoryProvider.overrideWith((ref) => repository)],
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.read(authRepositoryProvider).currentUser() != null;
    return MaterialApp(
      title: 'StreakBook',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: Builder(
        builder: (context) => signedIn ? _habitList(context) : _signIn(context),
      ),
    );
  }

  Widget _habitList(BuildContext context) => HabitListScreen(
    onOpenHabit: (id) => Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => HabitDetailScreen(habitId: id))),
    onSignedOut: () => Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (newContext) => _signIn(newContext)),
      (route) => false,
    ),
  );

  Widget _signIn(BuildContext context) => SignInScreen(
    onSignedIn: () => Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (newContext) => _habitList(newContext)),
    ),
  );
}
