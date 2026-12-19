import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo.dart';

class StorageHelper {
  static const _key = 'local_todos';

  static Future<List<Todo>> loadLocalTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final List data = jsonDecode(raw);
    return data.map((e) => Todo.fromJson(e, isLocal: true)).toList();
  }

  static Future<void> saveLocalTodos(List<Todo> todos) async {
    final prefs = await SharedPreferences.getInstance();
    final locals = todos.where((t) => t.isLocal).map((t) => t.toJson()).toList();
    await prefs.setString(_key, jsonEncode(locals));
  }
}