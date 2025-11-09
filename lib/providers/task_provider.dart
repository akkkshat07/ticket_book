import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/task.dart';

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];
  late SharedPreferences _prefs;

  List<Task> get tasks => _tasks;

  // Initialize provider and load data from storage
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _loadTasks();
  }

  // Load tasks from SharedPreferences
  Future<void> _loadTasks() async {
    try {
      final String? tasksJson = _prefs.getString('tasks');
      if (tasksJson != null) {
        final List<dynamic> decoded = jsonDecode(tasksJson);
        _tasks = decoded.map((item) => Task.fromJson(item as Map<String, dynamic>)).toList();
      }
      notifyListeners();
    } catch (e) {
      print('Error loading tasks: $e');
    }
  }

  // Save tasks to SharedPreferences
  Future<void> _saveTasks() async {
    try {
      final String encoded = jsonEncode(_tasks.map((t) => t.toJson()).toList());
      await _prefs.setString('tasks', encoded);
      notifyListeners();
    } catch (e) {
      print('Error saving tasks: $e');
    }
  }

  // Add a new task
  Future<void> addTask(String projectId, String name, {String? description}) async {
    final task = Task(projectId: projectId, name: name, description: description);
    _tasks.add(task);
    await _saveTasks();
  }

  // Update a task
  Future<void> updateTask(String id, String name, {String? description}) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index >= 0) {
      _tasks[index] = _tasks[index].copyWith(name: name, description: description);
      await _saveTasks();
    }
  }

  // Delete a task
  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    await _saveTasks();
  }

  // Get tasks by project ID
  List<Task> getTasksByProjectId(String projectId) {
    return _tasks.where((t) => t.projectId == projectId).toList();
  }

  // Get a task by ID
  Task? getTaskById(String id) {
    try {
      return _tasks.firstWhere((t) => t.id == id);
    } catch (e) {
      return null;
    }
  }

  // Delete all tasks for a project
  Future<void> deleteTasksByProjectId(String projectId) async {
    _tasks.removeWhere((t) => t.projectId == projectId);
    await _saveTasks();
  }

  // Get task count for a project
  int getTaskCountByProjectId(String projectId) {
    return _tasks.where((t) => t.projectId == projectId).length;
  }
}
