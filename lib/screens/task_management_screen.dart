import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/index.dart';
import '../dialogs/index.dart';

class TaskManagementScreen extends StatefulWidget {
  const TaskManagementScreen({Key? key}) : super(key: key);

  @override
  State<TaskManagementScreen> createState() => _TaskManagementScreenState();
}

class _TaskManagementScreenState extends State<TaskManagementScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        elevation: 0,
      ),
      body: Consumer3<TaskProvider, ProjectProvider, TimeEntryProvider>(
        builder: (context, taskProvider, projectProvider, timeEntryProvider, _) {
          if (taskProvider.tasks.isEmpty) {
            return const Center(
              child: Text('No tasks yet. Create a project and add tasks!'),
            );
          }
          return ListView.builder(
            itemCount: taskProvider.tasks.length,
            itemBuilder: (context, index) {
              final task = taskProvider.tasks[index];
              final project = projectProvider.getProjectById(task.projectId);
              final totalTime = timeEntryProvider.getTotalTimeByTaskId(task.id);
              final entryCount = timeEntryProvider.getEntriesByTaskId(task.id).length;
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text(task.name),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text('Project: ${project?.name ?? 'Unknown'}'),
                      Text('Entries: $entryCount'),
                      Text('Total Time: ${totalTime.toStringAsFixed(2)}h'),
                      if (task.description != null)
                        Text(task.description!),
                    ],
                  ),
                  trailing: PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        child: const Text('Edit'),
                        onTap: () {
                          // Edit functionality
                        },
                      ),
                      PopupMenuItem(
                        child: const Text('Delete'),
                        onTap: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Delete Task'),
                              content: const Text('Are you sure you want to delete this task? All associated time entries will also be deleted.'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Delete'),
                                ),
                              ],
                            ),
                          );
                          if (confirm ?? false) {
                            await timeEntryProvider.deleteEntriesByTaskId(task.id);
                            await taskProvider.deleteTask(task.id);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Task deleted')),
                              );
                            }
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
