// lib/home_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import 'add_task_screen.dart';
import 'models/task_model.dart';
import 'widgets/task_tile.dart';
import 'notification_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<TaskModel> _tasks = [];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  // Load tasks from SharedPreferences & sort & reschedule notifications
  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? tasksJson = prefs.getString('tasks');
    if (tasksJson != null) {
      final List decoded = jsonDecode(tasksJson);
      final loaded = decoded.map((e) => TaskModel.fromJson(e)).toList();
      setState(() {
        _tasks = loaded;
        _sortTasks();
      });

      // Reschedule notifications for all tasks (safe)
      for (final t in _tasks) {
        // cancel then schedule — avoids duplicates
        await NotificationService.instance.cancelTaskNotificationById(t.id);
        await NotificationService.instance.scheduleTaskNotification(t);
      }
    }
  }

  // Save tasks to SharedPreferences
  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String tasksJson = jsonEncode(_tasks.map((t) => t.toJson()).toList());
    await prefs.setString('tasks', tasksJson);
  }

  // Sort tasks by dueDate: tasks with dueDate null go to end
  void _sortTasks() {
    _tasks.sort((a, b) {
      final da = a.dueDate;
      final db = b.dueDate;
      if (da == null && db == null) return 0;
      if (da == null) return 1; // a after b
      if (db == null) return -1; // a before b
      return da.compareTo(db);
    });
  }

  // add task expects Map<String,dynamic> returned from AddTaskScreen
  Future<void> _addTask(Map<String, dynamic> taskData) async {
    final TaskModel newTask = TaskModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: taskData['title'],
      isDone: false,
      dueDate: taskData['dueDate'],
      createdAt: taskData['createdAt'],
    );

    setState(() {
      _tasks.add(newTask);
      _sortTasks();
    });

    await _saveTasks();

    // schedule notification 1 hour before dueDate (only if dueDate exists and in future)
    await NotificationService.instance.cancelTaskNotificationById(newTask.id);
    await NotificationService.instance.scheduleTaskNotification(newTask);
  }

  Future<void> _toggleTask(int index) async {
    setState(() {
      _tasks[index] = _tasks[index].copyWith(isDone: !_tasks[index].isDone);
      _sortTasks();
    });
    await _saveTasks();
    // If a task was marked done, you may want to cancel its notification:
    if (_tasks[index].isDone) {
      await NotificationService.instance.cancelTaskNotificationById(_tasks[index].id);
    } else {
      // if undone, reschedule
      await NotificationService.instance.scheduleTaskNotification(_tasks[index]);
    }
  }

  Future<void> _deleteTask(int index) async {
    final removed = _tasks[index];
    setState(() {
      _tasks.removeAt(index);
    });
    await _saveTasks();

    // cancel notification for this task
    await NotificationService.instance.cancelTaskNotificationById(removed.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📝 Smart To-Do'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.sort_by_alpha),
            onPressed: () {
              // toggle simple sorting: by due date (default) or by createdAt
              setState(() {
                // example: toggle - if currently sorted by dueDate, sort by createdAt
                // but default behavior keeps dueDate sorting; you can add a toggle var if needed
                _tasks.sort((a, b) {
                  final aCreated = a.createdAt;
                  final bCreated = b.createdAt;
                  if (aCreated == null && bCreated == null) return 0;
                  if (aCreated == null) return 1;
                  if (bCreated == null) return -1;
                  return aCreated.compareTo(bCreated);
                });
              });
            },
          ),
        ],
      ),
      body: _tasks.isEmpty
          ? const Center(
              child: Text(
                'No tasks yet!\nTap + to add one.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                return TaskTile(
                  task: _tasks[index],
                  onToggle: () => _toggleTask(index),
                  onDelete: () => _deleteTask(index),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.add),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddTaskScreen(),
            ),
          );
          if (result != null && result is Map<String, dynamic>) {
            await _addTask(result);
          }
        },
      ),
    );
  }
}
