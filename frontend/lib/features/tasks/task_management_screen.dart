import 'package:flutter/material.dart';
import 'task_service.dart';


class TaskManagementScreen extends StatefulWidget {
  final String userId;
  const TaskManagementScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<TaskManagementScreen> createState() => _TaskManagementScreenState();
}

  late Future<List<Map<String, dynamic>>> _futureTasks;
  bool _isCompleting = false;
  String? _completeError;

  @override
  void initState() {
    super.initState();
    _futureTasks = TaskService.fetchTasks(widget.userId);
  }

  Future<void> _markCompleted(String requestId) async {
    setState(() {
      _isCompleting = true;
      _completeError = null;
    });
    try {
      final success = await TaskService.completeTask(requestId, widget.userId);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task marked as completed!')),
        );
        setState(() {
          _futureTasks = TaskService.fetchTasks(widget.userId);
        });
      } else {
        setState(() => _completeError = 'Failed to complete task.');
      }
    } catch (e) {
      setState(() => _completeError = 'Error: $e');
    } finally {
      setState(() => _isCompleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Tasks')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _futureTasks,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No tasks found.'));
          }
          final tasks = snapshot.data!;
          return ListView.builder(
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];
              final status = task['status'] ?? '';
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  title: Text(task['description'] ?? 'No description'),
                  subtitle: Text('Status: $status'),
                  trailing:
                      status != 'completed'
                          ? ElevatedButton(
                            onPressed:
                                _isCompleting
                                    ? null
                                    : () => _markCompleted(task['request_id']),
                            child:
                                _isCompleting
                                    ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                    : const Text('Mark as Completed'),
                          )
                          : const Icon(Icons.verified, color: Colors.green),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
