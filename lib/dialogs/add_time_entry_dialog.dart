import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/time_entry_provider.dart';
import '../providers/project_provider.dart';
import '../providers/task_provider.dart';

class AddTimeEntryDialog extends StatefulWidget {
  final Function()? onEntryAdded;

  const AddTimeEntryDialog({Key? key, this.onEntryAdded}) : super(key: key);

  @override
  State<AddTimeEntryDialog> createState() => _AddTimeEntryDialogState();
}

class _AddTimeEntryDialogState extends State<AddTimeEntryDialog> {
  late TextEditingController _notesController;
  String? _selectedProjectId;
  String? _selectedTaskId;
  DateTime _startTime = DateTime.now();
  DateTime _endTime = DateTime.now().add(const Duration(hours: 1));

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Time Entry'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Project dropdown
            Consumer2<ProjectProvider, TaskProvider>(
              builder: (context, projectProvider, taskProvider, _) {
                return DropdownButtonFormField<String>(
                  value: _selectedProjectId,
                  decoration: const InputDecoration(
                    labelText: 'Project',
                    border: OutlineInputBorder(),
                  ),
                  items: projectProvider.projects.map((project) {
                    return DropdownMenuItem(
                      value: project.id,
                      child: Text(project.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedProjectId = value;
                      _selectedTaskId = null;
                    });
                  },
                );
              },
            ),
            const SizedBox(height: 16),
            // Task dropdown
            Consumer<TaskProvider>(
              builder: (context, taskProvider, _) {
                if (_selectedProjectId == null) {
                  return const SizedBox.shrink();
                }
                final tasks = taskProvider.getTasksByProjectId(_selectedProjectId!);
                return DropdownButtonFormField<String>(
                  value: _selectedTaskId,
                  decoration: const InputDecoration(
                    labelText: 'Task',
                    border: OutlineInputBorder(),
                  ),
                  items: tasks.map((task) {
                    return DropdownMenuItem(
                      value: task.id,
                      child: Text(task.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedTaskId = value;
                    });
                  },
                );
              },
            ),
            const SizedBox(height: 16),
            // Start time
            Row(
              children: [
                Expanded(
                  child: Text('Start: ${_startTime.toString().split('.')[0]}'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final picked = await showDateTimePicker(context, _startTime);
                    if (picked != null) {
                      setState(() => _startTime = picked);
                    }
                  },
                  child: const Text('Change'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // End time
            Row(
              children: [
                Expanded(
                  child: Text('End: ${_endTime.toString().split('.')[0]}'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final picked = await showDateTimePicker(context, _endTime);
                    if (picked != null) {
                      setState(() => _endTime = picked);
                    }
                  },
                  child: const Text('Change'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Notes
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (Optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            if (_selectedProjectId != null && _selectedTaskId != null && _startTime.isBefore(_endTime)) {
              await context.read<TimeEntryProvider>().addTimeEntry(
                _selectedProjectId!,
                _selectedTaskId!,
                _startTime,
                _endTime,
                notes: _notesController.text.isEmpty ? null : _notesController.text,
              );
              if (widget.onEntryAdded != null) {
                widget.onEntryAdded!();
              }
              if (mounted) {
                Navigator.pop(context);
              }
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please fill all required fields')),
              );
            }
          },
          child: const Text('Add Entry'),
        ),
      ],
    );
  }

  Future<DateTime?> showDateTimePicker(BuildContext context, DateTime initialDateTime) async {
    final date = await showDatePicker(
      context: context,
      initialDate: initialDateTime,
      firstDate: DateTime(2020),
      lastDate: DateTime(2025),
    );
    if (date != null && mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(initialDateTime),
      );
      if (time != null) {
        return DateTime(date.year, date.month, date.day, time.hour, time.minute);
      }
    }
    return null;
  }
}
