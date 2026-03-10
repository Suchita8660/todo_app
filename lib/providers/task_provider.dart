import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/task_service.dart';

class TaskProvider extends ChangeNotifier {
  final TaskService _service = TaskService();

  List<Task> tasks = [];

  Future<void> loadTasks() async {
    tasks = await _service.fetchTasks();
    notifyListeners();
  }

  Future<void> addTask(String title) async {
    await _service.addTask(title);
    await loadTasks();
  }

  Future<void> toggleTask(Task task) async {
    task.isCompleted = !task.isCompleted;
    await _service.updateTask(task);
    await loadTasks();
  }

  Future<void> deleteTask(String id) async {
    await _service.deleteTask(id);
    await loadTasks();
  }

  Future<void> updateTask(Task task) async {
    await _service.updateTask(task);
    await loadTasks();
  }

}