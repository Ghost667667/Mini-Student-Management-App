import 'package:flutter/foundation.dart';

import '../data/starter_data.dart';
import '../models/student.dart';

/// Holds the student list plus the current search / filter state.
///
/// The UI listens to this object and rebuilds whenever it changes, so all
/// business logic lives here and can be unit tested without widgets.
class StudentStore extends ChangeNotifier {
  StudentStore({List<Student>? initialStudents})
      : _students = List<Student>.of(initialStudents ?? const []) {
    for (final student in _students) {
      if (student.id >= _nextId) _nextId = student.id + 1;
    }
  }

  final List<Student> _students;
  int _nextId = 1;
  String _searchQuery = '';
  String? _courseFilter; // null = all courses

  String get searchQuery => _searchQuery;
  String? get courseFilter => _courseFilter;
  int get totalCount => _students.length;
  bool get hasActiveFilters => _searchQuery.isNotEmpty || _courseFilter != null;

  /// Every student, unfiltered.
  List<Student> get students => List.unmodifiable(_students);

  /// Students matching the current name search AND course filter.
  List<Student> get filteredStudents {
    final query = _searchQuery.toLowerCase();
    return _students.where((student) {
      final matchesName = student.name.toLowerCase().contains(query);
      final matchesCourse =
          _courseFilter == null || student.course == _courseFilter;
      return matchesName && matchesCourse;
    }).toList();
  }

  /// Options for the course filter: the standard courses plus any course
  /// that appears in the data, sorted alphabetically.
  List<String> get courses {
    final all = <String>{
      ...availableCourses,
      ..._students.map((student) => student.course),
    }.toList()
      ..sort();
    return all;
  }

  /// True if a student with the same name and course already exists.
  bool isDuplicate(String name, String course) {
    final normalised = name.trim().toLowerCase();
    return _students.any((student) =>
        student.name.toLowerCase() == normalised && student.course == course);
  }

  Student addStudent({
    required String name,
    required String course,
    required int age,
  }) {
    final student = Student(
      id: _nextId++,
      name: name.trim(),
      course: course,
      age: age,
    );
    _students.add(student);
    notifyListeners();
    return student;
  }

  /// Removes the student with [id]. Returns its former position (used by
  /// "Undo"), or -1 if no such student exists.
  int deleteStudent(int id) {
    final index = _students.indexWhere((student) => student.id == id);
    if (index == -1) return -1;
    _students.removeAt(index);
    notifyListeners();
    return index;
  }

  /// Puts a deleted student back at [index] (undo).
  void restoreStudent(Student student, int index) {
    final safeIndex = index.clamp(0, _students.length).toInt();
    _students.insert(safeIndex, student);
    notifyListeners();
  }

  void setSearchQuery(String query) {
    final trimmed = query.trim();
    if (trimmed == _searchQuery) return;
    _searchQuery = trimmed;
    notifyListeners();
  }

  void setCourseFilter(String? course) {
    if (course == _courseFilter) return;
    _courseFilter = course;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _courseFilter = null;
    notifyListeners();
  }
}
