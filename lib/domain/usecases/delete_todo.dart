import '../../core/entities/todo.dart';

List<Todo> deleteTodo(List<Todo> todos, int id) {
  return todos.where((todo) => todo.id != id).toList();
}
