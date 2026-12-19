import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/todo.dart';

class TodoService {
  final http.Client client;
  TodoService({http.Client? client}) : client = client ?? http.Client();

  static const _url = 'https://jsonplaceholder.typicode.com/todos';

  Future<List<Todo>> fetchTodos() async {
    final res = await client
        .get(Uri.parse(_url))
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw Exception('Server error (${res.statusCode})');
    }
    final List data = jsonDecode(res.body);
    return data.map((e) => Todo.fromJson(e)).toList();
  }
}