import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/index.dart';
import '../dialogs/index.dart';

class TimeEntryScreen extends StatefulWidget {
  const TimeEntryScreen({Key? key}) : super(key: key);

  @override
  State<TimeEntryScreen> createState() => _TimeEntryScreenState();
}

class _TimeEntryScreenState extends State<TimeEntryScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Time Entries'),
        elevation: 0,
      ),
      body: Consumer3<TimeEntryProvider, ProjectProvider, TaskProvider>(
        builder: (context, timeEntryProvider, projectProvider, taskProvider, _) {
          if (timeEntryProvider.timeEntries.isEmpty) {
            return const Center(
              child: Text('No time entries yet. Add one to get started!'),
            );
          }
          
          // Group entries by date
          final groupedEntries = timeEntryProvider.getEntriesGroupedByDate();
          final sortedDates = groupedEntries.keys.toList()..sort((a, b) => b.compareTo(a));
          
          return ListView.builder(
            itemCount: sortedDates.length,
            itemBuilder: (context, dateIndex) {
              final dateKey = sortedDates[dateIndex];
              final entries = groupedEntries[dateKey]!;
              final totalDuration = entries.fold<double>(0.0, (sum, e) => sum + e.durationInHours);
              
              return Card(
                margin: const EdgeInsets.all(8),
                child: ExpansionTile(
                  title: Text(
                    dateKey,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('Total: ${totalDuration.toStringAsFixed(2)}h'),
                  children: [
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: entries.length,
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        final project = projectProvider.getProjectById(entry.projectId);
                        final task = taskProvider.getTaskById(entry.taskId);
                        return ListTile(
                          title: Text('${project?.name} - ${task?.name}'),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${entry.startTime.toString().split('.')[0]} - ${entry.endTime.toString().split('.')[0]}'),
                              Text('Duration: ${entry.durationInHours.toStringAsFixed(2)}h'),
                              if (entry.notes != null && entry.notes!.isNotEmpty)
                                Text('Notes: ${entry.notes}'),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Delete Entry'),
                                  content: const Text('Are you sure you want to delete this time entry?'),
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
                                await timeEntryProvider.deleteTimeEntry(entry.id);
                                if (mounted) {
                                  setState(() {});
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Entry deleted')),
                                  );
                                }
                              }
                            },
                          ),
                        );
                      },
                    ),
                  ],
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
            builder: (context) => AddTimeEntryDialog(
              onEntryAdded: () {
                setState(() {});
              },
            ),
          );
        },
        tooltip: 'Add Time Entry',
        child: const Icon(Icons.add),
      ),
    );
  }
}
