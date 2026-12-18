import 'package:flutter/material.dart';

import '../models/student.dart';
import '../state/student_store.dart';
import '../widgets/search_filter_bar.dart';
import '../widgets/student_form.dart';
import '../widgets/student_list.dart';

/// The single screen of the app.
///
/// * Wide screens (desktop / tablet landscape): form on the left, list on
///   the right.
/// * Narrow screens (phones): list only, with a button that opens the form
///   in a bottom sheet.
class StudentListScreen extends StatelessWidget {
  const StudentListScreen({super.key, required this.store});

  final StudentStore store;

  /// Width at which the form moves from a bottom sheet to a side panel.
  static const double wideLayoutBreakpoint = 840;

  void _showSnackBar(BuildContext context, String message,
      {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }

  void _onStudentAdded(BuildContext context, Student student) {
    _showSnackBar(context, '${student.name} added');
  }

  Future<void> _openFormSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true, // lets the sheet grow above the keyboard
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: StudentForm(
            store: store,
            onAdded: (student) {
              Navigator.of(sheetContext).pop();
              _onStudentAdded(context, student);
            },
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Student student) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete student?'),
        content: Text('Remove ${student.name} from the list?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final index = store.deleteStudent(student.id);
    if (index == -1 || !context.mounted) return;

    _showSnackBar(
      context,
      '${student.name} deleted',
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () => store.restoreStudent(student, index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= wideLayoutBreakpoint;

        final listPanel = _ListPanel(
          store: store,
          onDelete: (student) => _confirmDelete(context, student),
        );

        return Scaffold(
          appBar: AppBar(title: const Text('Student Manager')),
          floatingActionButton: isWide
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => _openFormSheet(context),
                  icon: const Icon(Icons.person_add),
                  label: const Text('Add student'),
                ),
          body: SafeArea(
            child: isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 360,
                        child: Card(
                          margin: const EdgeInsets.all(16),
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(20),
                            child: StudentForm(
                              store: store,
                              onAdded: (student) =>
                                  _onStudentAdded(context, student),
                            ),
                          ),
                        ),
                      ),
                      Expanded(child: listPanel),
                    ],
                  )
                : listPanel,
          ),
        );
      },
    );
  }
}

/// Search + filter controls, result count and the student records.
class _ListPanel extends StatelessWidget {
  const _ListPanel({required this.store, required this.onDelete});

  final StudentStore store;
  final ValueChanged<Student> onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SearchFilterBar(store: store),
          const SizedBox(height: 12),
          // Rebuilds only this part when the store changes.
          Expanded(
            child: ListenableBuilder(
              listenable: store,
              builder: (context, _) {
                final students = store.filteredStudents;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Showing ${students.length} of ${store.totalCount} students',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: students.isEmpty
                          ? _EmptyState(store: store)
                          : StudentList(students: students, onDelete: onDelete),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.store});

  final StudentStore store;

  @override
  Widget build(BuildContext context) {
    final filtered = store.hasActiveFilters;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            filtered ? Icons.search_off : Icons.school_outlined,
            size: 48,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(
            filtered
                ? 'No students match your search or filter.'
                : 'No students yet. Add the first one.',
            textAlign: TextAlign.center,
          ),
          if (filtered) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: store.clearFilters,
              child: const Text('Clear search and filter'),
            ),
          ],
        ],
      ),
    );
  }
}
