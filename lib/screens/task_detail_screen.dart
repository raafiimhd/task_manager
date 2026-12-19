import 'package:flutter/material.dart';
import '../models/todo.dart';

class TaskDetailScreen extends StatelessWidget {
  final Todo todo;
  const TaskDetailScreen({super.key, required this.todo});

  Widget _row(String label, String value) => ListTile(
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(value),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Task Details')),
      body: ListView(
        children: [
          _row('Task ID', todo.id.toString()),
          _row('User ID', todo.userId.toString()),
          _row('Title', todo.title),
          _row('Status', todo.completed ? 'Completed' : 'Pending'),
        ],
      ),
    );
  }
}