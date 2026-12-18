import 'package:flutter/material.dart';

import '../models/student.dart';

/// Displays student records: a table when there is enough width,
/// a list of cards otherwise.
class StudentList extends StatelessWidget {
  const StudentList({
    super.key,
    required this.students,
    required this.onDelete,
  });

  final List<Student> students;
  final ValueChanged<Student> onDelete;

  /// Width at which the cards are replaced by a table.
  static const double tableBreakpoint = 600;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return constraints.maxWidth >= tableBreakpoint
            ? _StudentTable(students: students, onDelete: onDelete)
            : _StudentCards(students: students, onDelete: onDelete);
      },
    );
  }
}

class _StudentTable extends StatelessWidget {
  const _StudentTable({required this.students, required this.onDelete});

  final List<Student> students;
  final ValueChanged<Student> onDelete;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          width: double.infinity,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Name')),
              DataColumn(label: Text('Course')),
              DataColumn(label: Text('Age'), numeric: true),
              DataColumn(label: Text('Actions')),
            ],
            rows: [
              for (final student in students)
                DataRow(
                  key: ValueKey(student.id),
                  cells: [
                    DataCell(Text(student.name)),
                    DataCell(Text(student.course)),
                    DataCell(Text('${student.age}')),
                    DataCell(_DeleteButton(
                      student: student,
                      onDelete: onDelete,
                    )),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StudentCards extends StatelessWidget {
  const _StudentCards({required this.students, required this.onDelete});

  final List<Student> students;
  final ValueChanged<Student> onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      // Bottom padding keeps the last card clear of the floating button.
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: students.length,
      itemBuilder: (context, index) {
        final student = students[index];
        return Card(
          key: ValueKey(student.id),
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              child: Text(student.name.substring(0, 1).toUpperCase()),
            ),
            title: Text(student.name),
            subtitle: Text('${student.course}\nAge ${student.age}'),
            isThreeLine: true,
            trailing: _DeleteButton(student: student, onDelete: onDelete),
          ),
        );
      },
    );
  }
}

class _DeleteButton extends StatelessWidget {
  const _DeleteButton({required this.student, required this.onDelete});

  final Student student;
  final ValueChanged<Student> onDelete;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Delete ${student.name}',
      icon: const Icon(Icons.delete_outline),
      color: Theme.of(context).colorScheme.error,
      onPressed: () => onDelete(student),
    );
  }
}
