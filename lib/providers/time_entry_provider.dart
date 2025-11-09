import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/time_entry.dart';

class TimeEntryProvider extends ChangeNotifier {
  List<TimeEntry> _timeEntries = [];
  late SharedPreferences _prefs;

  List<TimeEntry> get timeEntries => _timeEntries;

  // Initialize provider and load data from storage
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _loadTimeEntries();
  }

  // Load time entries from SharedPreferences
  Future<void> _loadTimeEntries() async {
    try {
      final String? entriesJson = _prefs.getString('timeEntries');
      if (entriesJson != null) {
        final List<dynamic> decoded = jsonDecode(entriesJson);
        _timeEntries = decoded.map((item) => TimeEntry.fromJson(item as Map<String, dynamic>)).toList();
      }
      notifyListeners();
    } catch (e) {
      print('Error loading time entries: $e');
    }
  }

  // Save time entries to SharedPreferences
  Future<void> _saveTimeEntries() async {
    try {
      final String encoded = jsonEncode(_timeEntries.map((e) => e.toJson()).toList());
      await _prefs.setString('timeEntries', encoded);
      notifyListeners();
    } catch (e) {
      print('Error saving time entries: $e');
    }
  }

  // Add a new time entry
  Future<void> addTimeEntry(
    String projectId,
    String taskId,
    DateTime startTime,
    DateTime endTime, {
    String? notes,
  }) async {
    final entry = TimeEntry(
      projectId: projectId,
      taskId: taskId,
      startTime: startTime,
      endTime: endTime,
      notes: notes,
    );
    _timeEntries.add(entry);
    await _saveTimeEntries();
  }

  // Update a time entry
  Future<void> updateTimeEntry(
    String id,
    DateTime startTime,
    DateTime endTime, {
    String? notes,
  }) async {
    final index = _timeEntries.indexWhere((e) => e.id == id);
    if (index >= 0) {
      _timeEntries[index] = _timeEntries[index].copyWith(
        startTime: startTime,
        endTime: endTime,
        notes: notes,
      );
      await _saveTimeEntries();
    }
  }

  // Delete a time entry
  Future<void> deleteTimeEntry(String id) async {
    _timeEntries.removeWhere((e) => e.id == id);
    await _saveTimeEntries();
  }

  // Get time entries by project ID
  List<TimeEntry> getEntriesByProjectId(String projectId) {
    return _timeEntries.where((e) => e.projectId == projectId).toList();
  }

  // Get time entries by task ID
  List<TimeEntry> getEntriesByTaskId(String taskId) {
    return _timeEntries.where((e) => e.taskId == taskId).toList();
  }

  // Get time entry by ID
  TimeEntry? getTimeEntryById(String id) {
    try {
      return _timeEntries.firstWhere((e) => e.id == id);
    } catch (e) {
      return null;
    }
  }

  // Delete all entries for a project
  Future<void> deleteEntriesByProjectId(String projectId) async {
    _timeEntries.removeWhere((e) => e.projectId == projectId);
    await _saveTimeEntries();
  }

  // Delete all entries for a task
  Future<void> deleteEntriesByTaskId(String taskId) async {
    _timeEntries.removeWhere((e) => e.taskId == taskId);
    await _saveTimeEntries();
  }

  // Get total time spent on a project (in hours)
  double getTotalTimeByProjectId(String projectId) {
    final entries = getEntriesByProjectId(projectId);
    return entries.fold(0.0, (sum, e) => sum + e.durationInHours);
  }

  // Get total time spent on a task (in hours)
  double getTotalTimeByTaskId(String taskId) {
    final entries = getEntriesByTaskId(taskId);
    return entries.fold(0.0, (sum, e) => sum + e.durationInHours);
  }

  // Group entries by date
  Map<String, List<TimeEntry>> getEntriesGroupedByDate() {
    Map<String, List<TimeEntry>> grouped = {};
    for (var entry in _timeEntries) {
      final dateKey = '${entry.startTime.year}-${entry.startTime.month.toString().padLeft(2, '0')}-${entry.startTime.day.toString().padLeft(2, '0')}';
      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(entry);
    }
    return grouped;
  }

  // Get entries for a specific date
  List<TimeEntry> getEntriesByDate(DateTime date) {
    return _timeEntries.where((e) {
      return e.startTime.year == date.year &&
          e.startTime.month == date.month &&
          e.startTime.day == date.day;
    }).toList();
  }
}
