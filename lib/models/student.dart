/// A single student record.
class Student {
  const Student({
    required this.id,
    required this.name,
    required this.course,
    required this.age,
  });

  /// Unique within the app session; assigned by [StudentStore].
  final int id;
  final String name;
  final String course;
  final int age;

  /// Builds a student from one entry of the starter JSON.
  factory Student.fromJson(Map<String, dynamic> json, {required int id}) {
    return Student(
      id: id,
      name: json['name'] as String,
      course: json['course'] as String,
      age: json['age'] as int,
    );
  }

  Map<String, dynamic> toJson() => {'name': name, 'course': course, 'age': age};
}
