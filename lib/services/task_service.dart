import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task_model.dart';

class TaskService {
  final String baseUrl =
      "https://todo-task-fe233-default-rtdb.firebaseio.com/tasks";

  Future<List<Task>> fetchTasks() async {
    final response = await http.get(Uri.parse("$baseUrl.json"));

    if (response.body == "null") return [];

    final data = json.decode(response.body) as Map<String, dynamic>;

    List<Task> tasks = [];

    data.forEach((key, value) {
      tasks.add(Task.fromJson(key, value));
    });

    return tasks;
  }

  Future<void> addTask(String title) async {
    await http.post(
      Uri.parse("$baseUrl.json"),
      body: json.encode({
        "title": title,
        "isCompleted": false,
      }),
    );
  }

  Future<void> updateTask(Task task) async {
    await http.patch(
      Uri.parse("$baseUrl/${task.id}.json"),
      body: json.encode({
        "title": task.title,
        "isCompleted": task.isCompleted,
      }),
    );
  }

  Future<void> deleteTask(String id) async {
    await http.delete(Uri.parse("$baseUrl/$id.json"));
  }
}