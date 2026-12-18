import 'package:flutter_test/flutter_test.dart';
import 'package:student_manager/data/starter_data.dart';
import 'package:student_manager/state/student_store.dart';

void main() {
  late StudentStore store;

  setUp(() {
    store = StudentStore(initialStudents: loadStarterStudents());
  });

  test('loads the three starter students', () {
    expect(store.students.map((s) => s.name), ['Ahmad', 'Siti', 'Daniel']);
  });

  test('addStudent appends a trimmed record with a new id', () {
    final added = store.addStudent(
      name: '  Mei Ling ',
      course: 'Data Science',
      age: 19,
    );
    expect(store.totalCount, 4);
    expect(added.name, 'Mei Ling');
    expect(store.students.map((s) => s.id).toSet().length, 4);
  });

  test('search matches part of the name, ignoring case', () {
    store.setSearchQuery('SI');
    expect(store.filteredStudents.map((s) => s.name), ['Siti']);
  });

  test('course filter and search combine', () {
    store.setCourseFilter('Computer Science');
    expect(store.filteredStudents.map((s) => s.name), ['Ahmad']);

    store.setSearchQuery('dan');
    expect(store.filteredStudents, isEmpty);

    store.clearFilters();
    expect(store.filteredStudents.length, 3);
  });

  test('deleteStudent removes the record and restoreStudent undoes it', () {
    final siti = store.students[1];
    final index = store.deleteStudent(siti.id);
    expect(index, 1);
    expect(store.students.map((s) => s.name), ['Ahmad', 'Daniel']);

    store.restoreStudent(siti, index);
    expect(store.students.map((s) => s.name), ['Ahmad', 'Siti', 'Daniel']);
  });

  test('deleteStudent returns -1 for an unknown id', () {
    expect(store.deleteStudent(999), -1);
    expect(store.totalCount, 3);
  });

  test('isDuplicate checks name (any case) within the same course', () {
    expect(store.isDuplicate('ahmad', 'Computer Science'), isTrue);
    expect(store.isDuplicate('Ahmad', 'Data Science'), isFalse);
  });
}
