import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'todo_bloc.dart';
import 'todo_event.dart';
import 'todo_state.dart';

class TodoScreen extends StatelessWidget {
  const TodoScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController();
    return Scaffold(
      appBar: AppBar(title: const Text('Todo')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Expanded(
              child: TextField(controller: controller),
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                if (controller.text.trim().isEmpty) return;
                context.read<TodoBloc>()
                    .add(AddTodo(controller.text.trim()));
                controller.clear();
              },
            ),
          ]),
        ),
        Expanded(
          child: BlocBuilder<TodoBloc, TodoState>(
            builder: (context, state) => ListView(
              children: state.todos.map((t) => CheckboxListTile(
                value: t.isDone,
                title: Text(t.title),
                onChanged: (_) => context.read<TodoBloc>()
                    .add(ToggleTodo(t.id)),
                secondary: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => context.read<TodoBloc>()
                      .add(DeleteTodo(t.id)),
                ),
              )).toList(),
            ),
          ),
        ),
      ]),
    );
  }
}
