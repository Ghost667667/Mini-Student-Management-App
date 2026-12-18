import 'dart:convert';

import '../models/student.dart';

/// Starter data exactly as given in the task brief.
const String starterStudentsJson = '''
[
  {"name":"Ahmad","course":"Computer Science","age":21},
  {"name":"Siti","course":"Information Technology","age":22},
  {"name":"Daniel","course":"Software Engineering","age":20}
]
''';

/// Courses offered in the "Add student" form and the course filter.
const List<String> availableCourses = [
  'Computer Science',
  'Cyber Security',
  'Data Science',
  'Information Technology',
  'Software Engineering',
];

/// Parses [starterStudentsJson] into [Student] objects with ids 1..n.
List<Student> loadStarterStudents() {
  final List<dynamic> decoded = jsonDecode(starterStudentsJson) as List<dynamic>;
  return [
    for (var i = 0; i < decoded.length; i++)
      Student.fromJson(decoded[i] as Map<String, dynamic>, id: i + 1),
  ];
}
