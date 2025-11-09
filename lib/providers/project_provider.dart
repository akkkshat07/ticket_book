import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/project.dart';

class ProjectProvider extends ChangeNotifier {
  List<Project> _projects = [];
  late SharedPreferences _prefs;

  List<Project> get projects => _projects;

  // Initialize provider and load data from storage
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _loadProjects();
  }

  // Load projects from SharedPreferences
  Future<void> _loadProjects() async {
    try {
      final String? projectsJson = _prefs.getString('projects');
      if (projectsJson != null) {
        final List<dynamic> decoded = jsonDecode(projectsJson);
        _projects = decoded.map((item) => Project.fromJson(item as Map<String, dynamic>)).toList();
      }
      notifyListeners();
    } catch (e) {
      print('Error loading projects: $e');
    }
  }

  // Save projects to SharedPreferences
  Future<void> _saveProjects() async {
    try {
      final String encoded = jsonEncode(_projects.map((p) => p.toJson()).toList());
      await _prefs.setString('projects', encoded);
      notifyListeners();
    } catch (e) {
      print('Error saving projects: $e');
    }
  }

  // Add a new project
  Future<void> addProject(String name, {String? description}) async {
    final project = Project(name: name, description: description);
    _projects.add(project);
    await _saveProjects();
  }

  // Update a project
  Future<void> updateProject(String id, String name, {String? description}) async {
    final index = _projects.indexWhere((p) => p.id == id);
    if (index >= 0) {
      _projects[index] = _projects[index].copyWith(name: name, description: description);
      await _saveProjects();
    }
  }

  // Delete a project
  Future<void> deleteProject(String id) async {
    _projects.removeWhere((p) => p.id == id);
    await _saveProjects();
  }

  // Get a project by ID
  Project? getProjectById(String id) {
    try {
      return _projects.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get project count
  int get projectCount => _projects.length;
}
