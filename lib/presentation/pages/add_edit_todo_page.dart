import 'package:flutter/material.dart';
import '../../core/entities/todo.dart';

class AddEditTodoPage extends StatefulWidget {
  final Function(Todo) onSave;
  final Todo? existing;

  const AddEditTodoPage({super.key, required this.onSave, this.existing});

  @override
  State<AddEditTodoPage> createState() => _AddEditTodoPageState();
}

class _AddEditTodoPageState extends State<AddEditTodoPage> {
  final _controller = TextEditingController();
  DateTime? _deadline;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      _controller.text = widget.existing!.text;
      _deadline = widget.existing!.deadline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing != null ? 'Editar tarea' : 'Agregar tarea'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _controller,
                  decoration: InputDecoration(
                    labelText: '¿Qué tienes que hacer?',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.edit_note),
                  ),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Escribe una tarea' : null,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Icon(Icons.calendar_today, color: Colors.deepPurple),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _deadline != null
                            ? 'Fecha límite: ${_deadline!.toLocal().toString().split(' ')[0]}'
                            : 'Sin fecha límite',
                        style: TextStyle(
                          color: _deadline != null ? Colors.black87 : Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.edit_calendar),
                      label: const Text('Elegir fecha'),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.deepPurple,
                      ),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _deadline ?? DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) {
                          setState(() => _deadline = picked);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.save),
                    label: const Text('Guardar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(fontSize: 18),
                    ),
                    onPressed: () {
                      if (_formKey.currentState?.validate() ?? false) {
                        final todo = Todo(
                          id: widget.existing?.id ?? DateTime.now().millisecondsSinceEpoch,
                          text: _controller.text.trim(),
                          completed: widget.existing?.completed ?? false,
                          deadline: _deadline,
                        );
                        widget.onSave(todo);
                        Navigator.pop(context);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}