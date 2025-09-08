import '../../core/entities/todo.dart';
import '../../domain/repositories/todo_repository.dart';
import '../datasources/local_todo_datasource.dart';
import '../models/todo_model.dart';

class TodoRepositoryImpl implements ITodoRepository {
  final LocalTodoDataSource _dataSource;

  TodoRepositoryImpl(this._dataSource);

  @override
  Future<List<Todo>> getTodos() async {
    final models = await _dataSource.fetchTodos();
    return models.map((e) => e.toEntity()).toList();
  }

  @override
  Future<void> saveTodos(List<Todo> todos) async {
    final models = todos.map((e) => TodoModel.fromEntity(e)).toList();
    await _dataSource.persistTodos(models);
  }
}
