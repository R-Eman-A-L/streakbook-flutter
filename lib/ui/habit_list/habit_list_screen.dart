import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:streak_book/di/providers.dart';
import 'package:streak_book/ui/habit_list/habit_list_view_model.dart';
import 'package:streak_book/ui/habit_list/quote_card.dart';

class HabitListScreen extends ConsumerStatefulWidget {
  final void Function(int id) onOpenHabit;
  final VoidCallback onSignedOut;

  const HabitListScreen({
    super.key,
    required this.onOpenHabit,
    required this.onSignedOut,
  });

  @override
  ConsumerState<HabitListScreen> createState() => _HabitListScreenState();
}

class _HabitListScreenState extends ConsumerState<HabitListScreen> {
  late final HabitListViewModel _viewModel;
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel = HabitListViewModel(
      ref.read(habitRepositoryProvider),
      ref.read(clockProvider),
      ref.read(quoteRepositoryProvider),
      ref.read(authRepositoryProvider),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('StreakBook'),
        actions: [
          TextButton(
            onPressed: () async {
              await _viewModel.onSignOut();
              if (!mounted) return;
              widget.onSignedOut();
            },
            child: const Text('Sign out'),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final state = _viewModel.state;
          final habits = state.habits;
          return Column(
            children: [
              QuoteCard(quote: state.quote, onRetry: _viewModel.onRetryQuote),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        labelText: 'New habit',
                        errorText: state.error,
                      ),
                      onChanged: (_) => _viewModel.onTextChanged(),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Add habit',
                    onPressed: () {
                      if (_viewModel.onAdd(_controller.text)) {
                        _controller.clear();
                      }
                    },
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              Text('${state.doneCount} of ${habits.length} done today'),
              Expanded(
                child: habits.isEmpty
                    ? const Center(child: Text('No habits yet'))
                    : ListView.builder(
                        itemCount: habits.length,
                        itemBuilder: (context, index) {
                          final habit = habits[index];
                          return ListTile(
                            title: Text(habit.name),
                            onTap: () => widget.onOpenHabit(habit.id),

                            onLongPress: () => _viewModel.onDelete(habit.id),
                            trailing: Checkbox(
                              value: state.doneTodayIds.contains(habit.id),
                              onChanged: (_) => _viewModel.onToggle(habit.id),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
