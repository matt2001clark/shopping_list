import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:collection/collection.dart'; // For IterableExtension

// DATA_MODEL
class Task {
  final String id;
  final String description;
  bool isCompleted;

  Task({
    required this.id,
    required this.description,
    this.isCompleted = false,
  });

  Task copyWith({
    String? id,
    String? description,
    bool? isCompleted,
  }) {
    return Task(
      id: id ?? this.id,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class TodoListModel extends ChangeNotifier {
  final List<Task> _tasks;

  TodoListModel() : _tasks = [];

  // Getter for an unmodifiable view of the tasks
  List<Task> get tasks => List.unmodifiable(_tasks);

  void addTask(String description) {
    if (description.trim().isEmpty) {
      return; // Do not add empty tasks
    }
    final String newId = DateTime.now().millisecondsSinceEpoch.toString();
    _tasks.add(Task(id: newId, description: description));
    notifyListeners();
  }

  void removeTask(String id) {
    _tasks.removeWhere((task) => task.id == id);
    notifyListeners();
  }

  void toggleTaskCompletion(String id) {
    final Task? taskToToggle = _tasks.firstWhereOrNull((task) => task.id == id);
    if (taskToToggle != null) {
      taskToToggle.isCompleted = !taskToToggle.isCompleted;
      notifyListeners();
    }
  }

  void clearAllTasks() {
    _tasks.clear();
    notifyListeners();
  }
}

// UI Implementation
void main() {
  runApp(const TodoApp());
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<TodoListModel>(
      create: (BuildContext context) => TodoListModel(),
      builder: (BuildContext context, Widget? child) {
        return MaterialApp(
          title: 'My To-Do List',
          theme: ThemeData(
            primarySwatch: Colors.blue,
            visualDensity: VisualDensity.adaptivePlatformDensity,
          ),
          home: const TodoListScreen(),
        );
      },
    );
  }
}

class TodoListScreen extends StatelessWidget {
  const TodoListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping List'),
        elevation: 0,
      ),
      body: Consumer<TodoListModel>(
        builder: (BuildContext context, TodoListModel todoList, Widget? child) {
          if (todoList.tasks.isEmpty) {
            return const Center(
              child: Text(
                'No items yet! Add one using the + button.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            );
          }
          return ListView.builder(
            itemCount: todoList.tasks.length,
            itemBuilder: (BuildContext context, int index) {
              final Task task = todoList.tasks[index];
              return TaskTile(task: task);
            },
          );
        },
      ),      
      // The bottomNavigationBar now contains the "Add New Task" button.
      bottomNavigationBar: BottomAppBar(
        color: Theme.of(context).appBarTheme.backgroundColor,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Consumer<TodoListModel>(
                builder: (BuildContext context, TodoListModel todoList, Widget? child) {
                  return TextButton.icon(
                    onPressed: todoList.tasks.isEmpty
                        ? null // Disable button if no tasks
                        : () {
                            Provider.of<TodoListModel>(context, listen: false).clearAllTasks();
                          },
                    icon: const Icon(Icons.delete_sweep, color: Colors.red),
                    label: const Text(
                      'Clear All Tasks',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 16.0),
                    ),
                    style: TextButton.styleFrom(
                      minimumSize: Size(150, 150),
                    ),
                  );
                },
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddTaskDialog(context),
                icon: const Icon(Icons.add),
                label: const Text(
                  'Add Shopping',
                  style: TextStyle(
                        fontSize: 16.0),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 122, 127, 131),
                  foregroundColor: Colors.white,
                  minimumSize: Size(150, 150)
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddTaskDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AddTaskDialog(
          onAddTask: (String description) {
            Provider.of<TodoListModel>(context, listen: false).addTask(description);
          },
        );
      },
    );
  }
}

class TaskTile extends StatelessWidget {
  final Task task;

  const TaskTile({
    super.key,
    required this.task,
  });

  @override
  Widget build(BuildContext context) {
    final TodoListModel todoList = Provider.of<TodoListModel>(context, listen: false);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      elevation: 1.0,
      child: ListTile(
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (bool? newValue) {
            if (newValue != null) {
              todoList.toggleTaskCompletion(task.id);
            }
          },
        ),
        title: Text(
          task.description,
          style: TextStyle(
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
            color: task.isCompleted ? Colors.grey : Colors.black,
          ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          color: Colors.red,
          onPressed: () {
            todoList.removeTask(task.id);
          },
        ),
      ),
    );
  }
}

class AddTaskDialog extends StatefulWidget {
  final void Function(String description) onAddTask;

  const AddTaskDialog({
    super.key,
    required this.onAddTask,
  });

  @override
  State<AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  final TextEditingController _taskController = TextEditingController();

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add New Task'),
      content: TextField(
        controller: _taskController,
        decoration: const InputDecoration(
          hintText: 'Enter task description',
          border: OutlineInputBorder(),
        ),
        autofocus: true,
        onSubmitted: (String description) {
          // Allow adding task by pressing enter on keyboard
          if (description.trim().isNotEmpty) {
            widget.onAddTask(description);
            Navigator.of(context).pop();
          }
        },
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final String description = _taskController.text.trim();
            if (description.isNotEmpty) {
              widget.onAddTask(description);
              Navigator.of(context).pop();
            }
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}