import '../../core/entities/todo.dart';

class TodoModel {
  final int id;
  final String text;
  final bool completed;
  final DateTime? deadline;

  TodoModel({
    required this.id,
    required this.text,
    required this.completed,
    this.deadline,
  });

  factory TodoModel.fromEntity(Todo todo) => TodoModel(
        id: todo.id,
        text: todo.text,
        completed: todo.completed,
        deadline: todo.deadline,
      );

  Todo toEntity() => Todo(
        id: id,
        text: text,
        completed: completed,
        deadline: deadline,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'text': text,
        'completed': completed,
        'deadline': deadline?.millisecondsSinceEpoch,
      };

  factory TodoModel.fromMap(Map<String, dynamic> map) => TodoModel(
        id: map['id'],
        text: map['text'],
        completed: map['completed'],
        deadline: map['deadline'] != null
            ? DateTime.fromMillisecondsSinceEpoch(map['deadline'])
            : null,
      );
}
