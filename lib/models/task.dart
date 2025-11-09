import 'package:uuid/uuid.dart';

class Task {
  final String id;
  final String projectId;
  final String name;
  final String? description;
  final DateTime createdAt;

  Task({
    String? id,
    required this.projectId,
    required this.name,
    this.description,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  // Convert Task to JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'projectId': projectId,
    'name': name,
    'description': description,
    'createdAt': createdAt.toIso8601String(),
  };

  // Create Task from JSON
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      projectId: json['projectId'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  // Create a copy with modified fields
  Task copyWith({
    String? id,
    String? projectId,
    String? name,
    String? description,
    DateTime? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      name: name ?? this.name,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() => 'Task(id: $id, name: $name, projectId: $projectId)';
}
