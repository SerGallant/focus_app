import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/task_store.dart';
import '../../state/token_store.dart';
import '../../models/task.dart';

class PlannerPage extends StatelessWidget {
  const PlannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<TaskStore>();
    final tasks = store.tasks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Planner'),
        actions: [
          IconButton(
            tooltip: 'Clear completed',
            onPressed: tasks.any((t) => t.done) ? store.clearCompleted : null,
            icon: const Icon(Icons.cleaning_services_outlined),
          ),
        ],
      ),
      body: !store.isLoaded
          ? const Center(child: CircularProgressIndicator())
          : tasks.isEmpty
              ? const Center(child: Text('No tasks yet. Add one below!'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: tasks.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final t = tasks[i];
                    return Dismissible(
                      key: ValueKey(t.id),
                      background: Container(
                        color: const Color.fromRGBO(255, 0, 0, 0.2),
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: const Icon(Icons.delete, color: Colors.red),
                      ),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) => store.deleteTask(t.id),
                      child: ListTile(
                        leading: Checkbox(
                          value: t.done,
                          onChanged: (_) async {
                            final taskStore = context.read<TaskStore>();
                            final tokenStore = context.read<TokenStore>();
                            final messenger = ScaffoldMessenger.of(context);
                            final tokens = await _handleToggleDone(taskStore, tokenStore, t);
                            if (tokens != null) {
                              messenger.showSnackBar(
                                SnackBar(content: Text('Task complete: +$tokens token${tokens > 1 ? 's' : ''}')),
                              );
                            }
                          },
                        ),
                        title: Text(
                          t.title,
                          style: TextStyle(
                            decoration:
                                t.done ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        subtitle: t.minutes != null
                            ? Text('${t.minutes} min')
                            : null,
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Add task'),
        onPressed: () => _showAddDialog(context),
      ),
    );
  }

  // Do the async store work without touching BuildContext.
  Future<int?> _handleToggleDone(TaskStore taskStore, TokenStore tokenStore, Task t) async {
    final becameDone = await taskStore.toggleDone(t.id);
    if (!becameDone) return null; // unchecking — no reward

    final minutes = t.minutes ?? 25;
    final tokens = (minutes / 25).ceil();
    await tokenStore.award(tokens);
    return tokens;
  }

  Future<void> _showAddDialog(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final minutesCtrl = TextEditingController();

    // Read TaskStore before awaiting the dialog so we don't use BuildContext after await.
    final taskStore = context.read<TaskStore>();

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('New task'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Title', hintText: 'Read chapter 3',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: minutesCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Minutes (optional)', hintText: '25',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Add')),
        ],
      ),
    );

    if (ok != true) return;
    final title = titleCtrl.text.trim();
    if (title.isEmpty) return;
    final minutes = int.tryParse(minutesCtrl.text.trim());

    await taskStore.addTask(title: title, minutes: minutes);
  }
}
