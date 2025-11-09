import 'package:uuid/uuid.dart';

class TimeEntry {
  final String id;
  final String projectId;
  final String taskId;
  final DateTime startTime;
  final DateTime endTime;
  final String? notes;
  final DateTime createdAt;

  TimeEntry({
    String? id,
    required this.projectId,
    required this.taskId,
    required this.startTime,
    required this.endTime,
    this.notes,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  // Calculate duration in minutes
  int get durationInMinutes => endTime.difference(startTime).inMinutes;

  // Calculate duration in hours
  double get durationInHours => durationInMinutes / 60.0;

  // Convert TimeEntry to JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'projectId': projectId,
    'taskId': taskId,
    'startTime': startTime.toIso8601String(),
    'endTime': endTime.toIso8601String(),
    'notes': notes,
    'createdAt': createdAt.toIso8601String(),
  };

  // Create TimeEntry from JSON
  factory TimeEntry.fromJson(Map<String, dynamic> json) {
    return TimeEntry(
      id: json['id'] as String,
      projectId: json['projectId'] as String,
      taskId: json['taskId'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  // Create a copy with modified fields
  TimeEntry copyWith({
    String? id,
    String? projectId,
    String? taskId,
    DateTime? startTime,
    DateTime? endTime,
    String? notes,
    DateTime? createdAt,
  }) {
    return TimeEntry(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      taskId: taskId ?? this.taskId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() => 'TimeEntry(id: $id, projectId: $projectId, taskId: $taskId, duration: ${durationInHours}h)';
}
