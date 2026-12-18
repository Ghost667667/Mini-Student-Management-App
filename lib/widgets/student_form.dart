import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/starter_data.dart';
import '../models/student.dart';
import '../state/student_store.dart';
import '../utils/validators.dart';

/// "Add student" form with validation.
///
/// Used both in the side panel (wide screens) and in the bottom sheet
/// (narrow screens).
class StudentForm extends StatefulWidget {
  const StudentForm({super.key, required this.store, this.onAdded});

  final StudentStore store;

  /// Called after a student has been added successfully.
  final ValueChanged<Student>? onAdded;

  @override
  State<StudentForm> createState() => _StudentFormState();
}

class _StudentFormState extends State<StudentForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  String? _course;

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final error = Validators.name(value);
    if (error != null) return error;
    final course = _course;
    if (course != null && widget.store.isDuplicate(value!, course)) {
      return 'This student is already in $course';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final student = widget.store.addStudent(
      name: _nameController.text,
      course: _course!,
      age: int.parse(_ageController.text.trim()),
    );

    _reset();
    widget.onAdded?.call(student);
  }

  void _reset() {
    _formKey.currentState!.reset();
    _nameController.clear();
    _ageController.clear();
    setState(() => _course = null);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Add student', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Name *'),
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            maxLength: Validators.maxNameLength,
            validator: _validateName,
          ),
          const SizedBox(height: 8),
          // A FormField wrapper so the dropdown takes part in validation.
          FormField<String>(
            validator: Validators.course,
            builder: (field) => InputDecorator(
              isEmpty: _course == null,
              decoration: InputDecoration(
                labelText: 'Course *',
                errorText: field.errorText,
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _course,
                  isExpanded: true,
                  isDense: true,
                  items: [
                    for (final course in availableCourses)
                      DropdownMenuItem<String>(
                        value: course,
                        child: Text(course, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (value) {
                    setState(() => _course = value);
                    field.didChange(value);
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _ageController,
            decoration: const InputDecoration(
              labelText: 'Age *',
              helperText:
                  'Between ${Validators.minAge} and ${Validators.maxAge}',
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ],
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
            validator: Validators.age,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _reset,
                  child: const Text('Clear'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
