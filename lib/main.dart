import 'package:flutter/material.dart';
import 'helpers/database_helper.dart';
import 'models/todo.dart';

void main() {
  runApp(const MyApp());
}

// Root widget of the application
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simple To-Do List',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const TodoListScreen(),
    );
  }
}

// The main screen that displays the list of tasks
class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  // List to hold our tasks
  List<Todo> _todos = [];

  // Loading state
  bool _isLoading = true;

  // Called when the widget is inserted into the tree.
  @override
  void initState() {
    super.initState();
    _refreshTodoList(); // Load data when app starts
  }

  // Fetch all tasks from the database and update the UI
  Future<void> _refreshTodoList() async {
    setState(() => _isLoading = true);
    final data = await DatabaseHelper().getTodos();
    setState(() {
      _todos = data;
      _isLoading = false;
    });
  }

  // Show a dialog to add or edit a task
  void _showFormDialog({Todo? todo}) {
    final TextEditingController _titleController = TextEditingController(
      text: todo != null ? todo.title : '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(todo == null ? 'New Task' : 'Edit Task'),
        content: TextField(
          controller: _titleController,
          decoration: const InputDecoration(hintText: 'Enter task title'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), // Close dialog
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_titleController.text.isEmpty) return;

              if (todo == null) {
                // Add new task
                await _addItem(_titleController.text);
              } else {
                // Update existing task
                await _updateItem(todo.id!, _titleController.text, todo.isDone);
              }

              // Clear controller and close dialog
              _titleController.clear();
              if (mounted) Navigator.pop(context);
            },
            child: Text(todo == null ? 'Add' : 'Update'),
          ),
        ],
      ),
    );
  }

  // Add a new item to the database
  Future<void> _addItem(String title) async {
    final newTodo = Todo(title: title, isDone: 0);
    await DatabaseHelper().insertTodo(newTodo);
    _refreshTodoList(); // Refresh the list to show the new item
  }

  // Update an item in the database
  Future<void> _updateItem(int id, String title, int isDone) async {
    final updatedTodo = Todo(id: id, title: title, isDone: isDone);
    await DatabaseHelper().updateTodo(updatedTodo);
    _refreshTodoList();
  }

  // Delete an item from the database
  Future<void> _deleteItem(int id) async {
    await DatabaseHelper().deleteTodo(id);
    // Show a snackbar to confirm deletion
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task deleted!')),
      );
    }
    _refreshTodoList();
  }

  // Toggle the "isDone" status
  Future<void> _toggleTaskStatus(Todo todo) async {
    final newStatus = todo.isDone == 1 ? 0 : 1;
    await _updateItem(todo.id!, todo.title, newStatus);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My To-Do List'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _todos.isEmpty
              ? const Center(
                  child: Text(
                    'No tasks yet. Add one!',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  itemCount: _todos.length,
                  itemBuilder: (context, index) {
                    final todo = _todos[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      child: ListTile(
                        // Checkbox to mark as done
                        leading: Checkbox(
                          value: todo.isDone == 1,
                          onChanged: (_) => _toggleTaskStatus(todo),
                        ),
                        // Title of the task
                        title: Text(
                          todo.title,
                          style: TextStyle(
                            decoration: todo.isDone == 1
                                ? TextDecoration.lineThrough // Strike through if done
                                : TextDecoration.none,
                            color: todo.isDone == 1 ? Colors.grey : Colors.black,
                          ),
                        ),
                        // Edit and Delete buttons
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Edit Button
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _showFormDialog(todo: todo),
                            ),
                            // Delete Button
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Delete Task?'),
                                  content: const Text('Are you sure you want to delete this task?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        _deleteItem(todo.id!);
                                        Navigator.pop(ctx);
                                      },
                                      child: const Text('Delete', style: TextStyle(color: Colors.red)),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      // Floating button to add new task
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFormDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
