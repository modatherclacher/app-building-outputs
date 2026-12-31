import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

const String _projectsKey = 'appbuilder.projects.v1';
const String _themeKey = 'appbuilder.theme.v1';

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope was not found above this context');
    return scope!.notifier!;
  }
}

class AppState extends ChangeNotifier {
  final List<Project> _projects = [];
  bool _loaded = false;
  bool _disposed = false;
  ThemeMode _themeMode = ThemeMode.system;
  int _tabIndex = 0;

  List<Project> get projects => List.unmodifiable(_projects);
  bool get loaded => _loaded;
  ThemeMode get themeMode => _themeMode;
  int get tabIndex => _tabIndex;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_projectsKey);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          final loadedProjects = <Project>[];
          for (final entry in decoded) {
            if (entry is Map) {
              final project =
                  Project.fromJson(Map<String, dynamic>.from(entry));
              if (project.id.isNotEmpty) loadedProjects.add(project);
            }
          }
          loadedProjects.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
          _projects
            ..clear()
            ..addAll(loadedProjects);
        }
      }
      final storedTheme = prefs.getString(_themeKey);
      _themeMode = switch (storedTheme) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
    } catch (_) {
      // Local storage is optional: the app keeps working in memory.
    }
    _loaded = true;
    _notify();
  }

  void selectTab(int index) {
    if (index < 0 || index > 2 || index == _tabIndex) return;
    _tabIndex = index;
    _notify();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    _notify();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeKey, mode.name);
    } catch (_) {
      // Keep the choice for this session if persistence is unavailable.
    }
  }

  Future<void> saveProject(Project project) async {
    final index = _projects.indexWhere((item) => item.id == project.id);
    if (index == -1) {
      _projects.add(project);
    } else {
      _projects[index] = project;
    }
    _projects.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    _notify();
    await _persistProjects();
  }

  Future<void> deleteProject(String id) async {
    _projects.removeWhere((project) => project.id == id);
    _notify();
    await _persistProjects();
  }

  Future<void> clearProjects() async {
    _projects.clear();
    _notify();
    await _persistProjects();
  }

  Future<void> _persistProjects() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(
        _projects.map((project) => project.toJson()).toList(),
      );
      await prefs.setString(_projectsKey, encoded);
    } catch (_) {
      // Keep the projects for this session if persistence is unavailable.
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
