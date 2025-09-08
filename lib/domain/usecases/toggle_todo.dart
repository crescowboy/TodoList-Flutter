import '../../core/entities/todo.dart';

List<Todo> toggleTodo(List<Todo> todos, int id) {
  return todos
      .map((todo) => todo.id == id
          ? todo.copyWith(completed: !todo.completed)
          : todo)
      .toList();
}
