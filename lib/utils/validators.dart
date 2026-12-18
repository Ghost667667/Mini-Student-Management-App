/// Form validation rules. Each function returns an error message, or null
/// when the value is valid (the contract Flutter's form fields expect).
class Validators {
  Validators._();

  static const int minAge = 16;
  static const int maxAge = 100;
  static const int maxNameLength = 50;

  // Starts with a letter; then letters, spaces, apostrophes, dots, hyphens.
  // Unicode-aware so names such as "Zoë" or "Nur Aïsha" are accepted.
  static final RegExp _namePattern =
      RegExp(r"^\p{L}[\p{L} .'\-]*$", unicode: true);

  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Name is required';
    if (text.length < 2) return 'Name must be at least 2 characters';
    if (text.length > maxNameLength) {
      return 'Name must be at most $maxNameLength characters';
    }
    if (!_namePattern.hasMatch(text)) {
      return 'Name can only contain letters, spaces, . \' and -';
    }
    return null;
  }

  static String? course(String? value) {
    if (value == null || value.trim().isEmpty) return 'Course is required';
    return null;
  }

  static String? age(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Age is required';
    final age = int.tryParse(text);
    if (age == null) return 'Age must be a whole number';
    if (age < minAge || age > maxAge) {
      return 'Age must be between $minAge and $maxAge';
    }
    return null;
  }
}
