import 'package:flutter/material.dart';
import 'package:task_manager/helper/storage_helper.dart';
import 'package:task_manager/screens/add_task_screen.dart';
import 'package:task_manager/screens/task_detail_screen.dart';
import '../main.dart';
import '../models/todo.dart';
import '../services/todo_service.dart';
import '../widgets/todo_tile.dart';

enum TodoFilter { all, completed, pending }

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  final _service = TodoService();
  List<Todo> _todos = [];
  bool _loading = true;
  String? _error;
  String _query = '';
  TodoFilter _filter = TodoFilter.all;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final local = await StorageHelper.loadLocalTodos();
      final remote = await _service.fetchTodos();
      setState(() => _todos = [...local, ...remote]);
    } catch (e) {
      setState(() => _error = 'Failed to load tasks.\n$e');
    } finally {
      setState(() => _loading = false);
    }
  }

  List<Todo> get _visible {
    return _todos.where((t) {
      final matchesSearch = t.title.toLowerCase().contains(_query.toLowerCase());
      final matchesFilter = switch (_filter) {
        TodoFilter.all => true,
        TodoFilter.completed => t.completed,
        TodoFilter.pending => !t.completed,
      };
      return matchesSearch && matchesFilter;
    }).toList();
  }

  Future<void> _addTask() async {
    final newTodo = await Navigator.push<Todo>(
      context,
      MaterialPageRoute(builder: (_) => const AddTaskScreen()),
    );
    if (newTodo != null) {
      setState(() => _todos.insert(0, newTodo));
      await StorageHelper.saveLocalTodos(_todos);
    }
  }

  Future<void> _toggle(Todo t, bool? v) async {
    setState(() => t.completed = v ?? false);
    if (t.isLocal) await StorageHelper.saveLocalTodos(_todos);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Manager'),
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: () => themeNotifier.value =
                themeNotifier.value == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTask,
        child: const Icon(Icons.add),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(_error!, textAlign: TextAlign.center),
            ),
            ElevatedButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    final items = _visible;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search by title',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Wrap(
          spacing: 8,
          children: TodoFilter.values
              .map((f) => ChoiceChip(
                    label: Text(f.name[0].toUpperCase() + f.name.substring(1)),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ))
              .toList(),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _load,
            child: items.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 120),
                      Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
                      SizedBox(height: 8),
                      Center(child: Text('No tasks found')),
                    ],
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final t = items[i];
                      return TodoTile(
                        todo: t,
                        onChanged: (v) => _toggle(t, v),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => TaskDetailScreen(todo: t)),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}