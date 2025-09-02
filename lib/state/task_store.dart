import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../services/task_service.dart';

class TaskStore extends ChangeNotifier {
  bool _loaded = false;
  List<Task> _tasks = [];

  bool get isLoaded => _loaded;
  List<Task> get tasks => List.unmodifiable(_tasks);

  Future<void> load() async {
    _tasks = await TaskService.getTasks();
    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async => TaskService.saveTasks(_tasks);

  Future<void> addTask({required String title, int? minutes}) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    _tasks = [..._tasks, Task(id: id, title: title, minutes: minutes)];
    await _persist();
    notifyListeners();
  }

  Future<bool> toggleDone(String id) async {
    bool? becameDone;
    _tasks = _tasks.map((t) {
      if (t.id == id) {
        final next = t.copyWith(done: !t.done);
        becameDone = next.done;
        return next;
      }
      return t;
    }).toList();
    await _persist();
    notifyListeners();
    return becameDone ?? false;
  }

  Future<void> deleteTask(String id) async {
    _tasks = _tasks.where((t) => t.id != id).toList();
    await _persist();
    notifyListeners();
  }

  Future<void> clearCompleted() async {
    _tasks = _tasks.where((t) => !t.done).toList();
    await _persist();
    notifyListeners();
  }
}
