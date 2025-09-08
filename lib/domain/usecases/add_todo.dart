import '../../core/entities/todo.dart';

List<Todo> addTodo(List<Todo> todos, Todo newTodo) {
  return [...todos, newTodo];
}
