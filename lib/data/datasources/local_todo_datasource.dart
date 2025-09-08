import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo_model.dart';

class LocalTodoDataSource {
  static const _key = 'TODOS';

  Future<List<TodoModel>> fetchTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_key);
    if (data == null) return [];
    final List decoded = json.decode(data);
    return decoded.map((e) => TodoModel.fromMap(e)).toList();
  }

  Future<void> persistTodos(List<TodoModel> todos) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = json.encode(todos.map((e) => e.toMap()).toList());
    await prefs.setString(_key, encoded);
  }
}
