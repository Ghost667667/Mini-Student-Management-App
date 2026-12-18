# Student Manager (Flutter)

A small responsive app that manages a list of students: view, add (with
validation), search by name, filter by course and delete.

## Requirements

- Flutter SDK 3.16 or newer (`flutter --version`)
- Chrome (for the web target), or an Android emulator / device, or a desktop
  toolchain

## How to run

From the project folder:

```bash
# 1. Generate the platform folders (android/, ios/, web/, windows/ ...).
#    Existing files such as lib/ and test/ are kept as they are.
flutter create --project-name student_manager .

# 2. Download dependencies
flutter pub get

# 3. Run (pick one)
flutter run -d chrome      # web - easiest way to try the responsive layout
flutter run -d windows     # Windows desktop (or macos / linux)
flutter run                # connected Android / iOS device or emulator
```

Run the tests:

```bash
flutter test
```

## Features

| Requirement | Where |
| --- | --- |
| Display student records | `lib/widgets/student_list.dart` - table on wide screens, cards on small screens, with a "Showing X of Y" count |
| Add a student through a form | `lib/widgets/student_form.dart` |
| Validation | `lib/utils/validators.dart` |
| Search by name | `lib/widgets/search_filter_bar.dart` + `StudentStore.filteredStudents` |
| Filter by course | same as above |
| Delete a student | confirmation dialog + "Undo" in `lib/screens/student_list_screen.dart` |
| Responsive layout | `LayoutBuilder` breakpoints (see below) |

### Validation rules

- **Name**: required, 2-50 characters, letters / spaces / `.` `'` `-` only,
  and not a duplicate of an existing student in the same course.
- **Course**: required, chosen from a fixed list (prevents typos that would
  break the course filter).
- **Age**: required, whole number between 16 and 100.

### Responsive behaviour

- **840 px and wider**: form in a side panel on the left, records on the right.
- **Narrower than 840 px**: records only; the "Add student" button opens the
  form in a bottom sheet.
- Records are shown as a table when the list area is at least 600 px wide,
  otherwise as cards. Search and filter sit side by side or stacked.

To try it on the web target, resize the browser window.

## Project structure

```
lib/
  main.dart                      App entry point and theme
  models/student.dart            Student data class
  data/starter_data.dart         Starter JSON from the brief + course list
  state/student_store.dart       App state and logic (ChangeNotifier)
  utils/validators.dart          Form validation rules
  screens/student_list_screen.dart   Page layout, add / delete flows
  widgets/
    search_filter_bar.dart       Search box + course dropdown
    student_form.dart            Add-student form
    student_list.dart            Table / card views of the records
test/
  validators_test.dart           Validation rules
  student_store_test.dart        Add, delete, undo, search, filter
  widget_test.dart               App loads and search works
```

## Design notes

- **State management**: a single `ChangeNotifier` (`StudentStore`) with
  `ListenableBuilder`. No third-party packages, so there is nothing extra to
  install and the logic is testable without widgets.
- **Data**: the starter JSON from the brief is parsed at start-up. Records
  are kept in memory, so changes reset when the app restarts (persistence was
  not part of the requirements).
