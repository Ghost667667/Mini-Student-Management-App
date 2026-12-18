import 'package:flutter/material.dart';

import 'data/starter_data.dart';
import 'screens/student_list_screen.dart';
import 'state/student_store.dart';

void main() {
  runApp(const StudentManagerApp());
}

class StudentManagerApp extends StatefulWidget {
  const StudentManagerApp({super.key});

  @override
  State<StudentManagerApp> createState() => _StudentManagerAppState();
}

class _StudentManagerAppState extends State<StudentManagerApp> {
  // Created once and kept for the lifetime of the app.
  late final StudentStore _store =
      StudentStore(initialStudents: loadStarterStudents());

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: StudentListScreen(store: _store),
    );
  }
}
