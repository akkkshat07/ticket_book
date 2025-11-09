import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/index.dart';
import '../dialogs/index.dart';

class ProjectManagementScreen extends StatefulWidget {
  const ProjectManagementScreen({Key? key}) : super(key: key);

  @override
  State<ProjectManagementScreen> createState() => _ProjectManagementScreenState();
}

class _ProjectManagementScreenState extends State<ProjectManagementScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Projects'),
        elevation: 0,
      ),
      body: Consumer3<ProjectProvider, TaskProvider, TimeEntryProvider>(
        builder: (context, projectProvider, taskProvider, timeEntryProvider, _) {
          if (projectProvider.projects.isEmpty) {
            return const Center(
              child: Text('No projects yet. Add one to get started!'),
            );
          }
          return ListView.builder(
            itemCount: projectProvider.projects.length,
            itemBuilder: (context, index) {
              final project = projectProvider.projects[index];
              final taskCount = taskProvider.getTaskCountByProjectId(project.id);
              final totalTime = timeEntryProvider.getTotalTimeByProjectId(project.id);
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text(project.name),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text('Tasks: $taskCount'),
                      Text('Total Time: ${totalTime.toStringAsFixed(2)}h'),
                      if (project.description != null)
                        Text(project.description!),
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
                              title: const Text('Delete Project'),
                              content: const Text('Are you sure you want to delete this project? All associated tasks and time entries will also be deleted.'),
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
                            await taskProvider.deleteTasksByProjectId(project.id);
                            await timeEntryProvider.deleteEntriesByProjectId(project.id);
                            await projectProvider.deleteProject(project.id);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Project deleted')),
                              );
                            }
                          }
                        },
                      ),
                    ],
                  ),
                  onTap: () {
                    // Navigate to project detail screen
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AddProjectDialog(
              onProjectAdded: () {
                setState(() {});
              },
            ),
          );
        },
        tooltip: 'Add Project',
        child: const Icon(Icons.add),
      ),
    );
  }
}
