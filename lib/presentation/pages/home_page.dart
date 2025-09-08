import 'package:flutter/material.dart';
import '../../core/entities/todo.dart';
import '../../data/datasources/local_todo_datasource.dart';
import '../../data/repositories/todo_repository_impl.dart';
import '../../domain/usecases/add_todo.dart';
import '../../domain/usecases/delete_todo.dart';
import '../../domain/usecases/toggle_todo.dart';
import '../../domain/usecases/update_todo.dart';
import '../pages/add_edit_todo_page.dart';
import '../widgets/todo_item.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final repo = TodoRepositoryImpl(LocalTodoDataSource());
  List<Todo> _todos = [];
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    _loadTodos();
  }

  Future<void> _loadTodos() async {
    final todos = await repo.getTodos();
    setState(() => _todos = todos);
  }

  Future<void> _saveTodos(List<Todo> todos) async {
    setState(() => _todos = todos);
    await repo.saveTodos(todos);
  }

  List<Todo> get _filteredTodos {
    switch (_filter) {
      case 'completed':
        return _todos.where((t) => t.completed).toList();
      case 'pending':
        return _todos.where((t) => !t.completed).toList();
      default:
        return _todos;
    }
  }

  void _openAddEditPage({Todo? todo}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditTodoPage(
          existing: todo,
          onSave: (newTodo) async {
            if (todo == null) {
              final updated = List<Todo>.from(_todos)..add(newTodo);
              await _saveTodos(updated);
            } else {
              final updated = _todos.map((t) => t.id == todo.id ? newTodo : t).toList();
              await _saveTodos(updated);
            }
          },
        ),
      ),
    ).then((_) => _loadTodos());
  }

  void _toggleTodo(Todo todo) async {
    final updated = _todos.map((t) {
      if (t.id == todo.id) {
        return Todo(
          id: t.id,
          text: t.text,
          completed: !t.completed,
          deadline: t.deadline,
        );
      }
      return t;
    }).toList();
    await _saveTodos(updated);
  }

  void _deleteTodo(Todo todo) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar tarea'),
        content: const Text('¿Estás seguro de que deseas eliminar esta tarea?'),
        actions: [
          TextButton(
            child: const Text('Cancelar'),
            onPressed: () => Navigator.of(context).pop(false),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white, 
            ),
            child: const Text('Eliminar'),
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (confirm == true) {
      final updated = _todos.where((t) => t.id != todo.id).toList();
      await _saveTodos(updated);
    }
  }

  Widget _buildFilterButton(String label, String value, IconData icon) {
    final isSelected = _filter == value;
    return Expanded(
      child: ElevatedButton(
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.deepPurple,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected ? Colors.deepPurple : Colors.white,
          foregroundColor: Colors.deepPurple,
          elevation: isSelected ? 4 : 0,
          side: BorderSide(color: Colors.deepPurple, width: 1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        onPressed: () {
          setState(() => _filter = value);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6FB),
      appBar: AppBar(
        title: const Text('Todo List'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
            decoration: const BoxDecoration(
              color: Colors.deepPurple,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.assignment_turned_in, color: Colors.white, size: 32),
                SizedBox(width: 12),
                Text(
                  '¡Mis tareas!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          // El resto del contenido SÍ tiene padding general
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      _buildFilterButton('Todas', 'all', Icons.list),
                      const SizedBox(width: 8),
                      _buildFilterButton('Pendientes', 'pending', Icons.pending_actions),
                      const SizedBox(width: 8),
                      _buildFilterButton('Completadas', 'completed', Icons.check_circle),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: _filteredTodos.isEmpty
                        ? Center(
                            child: Text(
                              'No hay tareas',
                              style: TextStyle(color: Colors.grey[600], fontSize: 18),
                            ),
                          )
                        : ListView.separated(
                            itemCount: _filteredTodos.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final todo = _filteredTodos[index];
                              return TodoItem(
                                todo: todo,
                                onEdit: () => _openAddEditPage(todo: todo),
                                onDelete: () => _deleteTodo(todo),
                                onToggle: () => _toggleTodo(todo),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
        onPressed: () => _openAddEditPage(),
      ),
    );
  }
}