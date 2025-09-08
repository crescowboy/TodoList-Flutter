class Todo {
  final int id;
  final String text;
  final bool completed;
  final DateTime? deadline;

  Todo({
    required this.id,
    required this.text,
    this.completed = false,
    this.deadline,
  });

  Todo copyWith({
    int? id,
    String? text,
    bool? completed,
    DateTime? deadline,
  }) {
    return Todo(
      id: id ?? this.id,
      text: text ?? this.text,
      completed: completed ?? this.completed,
      deadline: deadline ?? this.deadline,
    );
  }
}
