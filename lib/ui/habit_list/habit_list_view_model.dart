import 'package:flutter/foundation.dart';
import 'package:streak_book/data/auth_repository.dart';
import 'package:streak_book/data/clock.dart';
import 'package:streak_book/data/habit_repository.dart';
import 'package:streak_book/data/quote_repository.dart';
import 'package:streak_book/models/quote_state.dart';
import 'package:streak_book/ui/habit_list/habit_list_ui_state.dart';

class HabitListViewModel extends ChangeNotifier {
  HabitListViewModel(
    this._repository,
    this._clock,
    this._quoteRepository,
    this._authRepository,
  ) {
    _refresh();
    _loadQuote();
  }

  final HabitRepository _repository;
  final Clock _clock;
  final QuoteRepository _quoteRepository;
  final AuthRepository _authRepository;

  HabitListUiState _state = const HabitListUiState();
  HabitListUiState get state => _state;

  void _refresh([String? error]) {
    final habits = _repository.getHabits();
    final date = _clock.today();
    final doneTodayIds = habits
        .where((h) => h.completedDates.contains(date))
        .map((h) => h.id)
        .toSet();
    final doneCount = doneTodayIds.length;
    _state = HabitListUiState(
      habits: habits,
      doneCount: doneCount,
      doneTodayIds: doneTodayIds,
      error: error,
      quote: _state.quote,
    );
    notifyListeners();
  }

  Future<void> _loadQuote() async {
    _state = _state.copyWith(quote: QuoteLoading());
    notifyListeners();
    try {
      final quote = await _quoteRepository.getQuote();
      _state = _state.copyWith(quote: QuoteSuccess(quote));
    } catch (e) {
      debugPrint('Quote failed: $e');
      _state = _state.copyWith(quote: QuoteError("Couldn't load the quote"));
    }
    notifyListeners();
  }

  void onRetryQuote() {
    _loadQuote();
  }

  void onToggle(int id) {
    final date = _clock.today();
    _repository.toggle(id, date);
    _refresh();
  }

  void onDelete(int id) {
    _repository.delete(id);
    _refresh();
  }

  bool onAdd(String name) {
    final problem = _validate(name);
    if (problem != null) {
      _refresh(problem);
      return false;
    }

    _repository.add(name);
    _refresh();
    return true;
  }

  Future<void> onSignOut() => _authRepository.signOut();

  void onTextChanged() {
    if (_state.error == null) return;

    _refresh();
  }

  String? _validate(String value) {
    final habits = _repository.getHabits();
    final name = value.trim();

    if (name.isEmpty) return "Enter a habit name";
    if (habits.any((h) => h.name == name)) {
      return 'You already have that habit';
    }

    return null;
  }
}
