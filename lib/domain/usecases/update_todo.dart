import '../../core/entities/todo.dart';

List<Todo> updateTodo(List<Todo> todos, Todo updatedTodo) {
  return todos.map((todo) => todo.id == updatedTodo.id ? updatedTodo : todo).toList();
}
