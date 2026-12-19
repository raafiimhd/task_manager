class Todo {
  final int id;
  final int userId;
  final String title;
  bool completed;
  final bool isLocal;

  Todo({
    required this.id,
    required this.userId,
    required this.title,
    required this.completed,
    this.isLocal = false,
  });

  factory Todo.fromJson(Map<String, dynamic> json, {bool isLocal = false}) => Todo(
        id: json['id'],
        userId: json['userId'],
        title: json['title'],
        completed: json['completed'],
        isLocal: isLocal,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'title': title,
        'completed': completed,
      };
}