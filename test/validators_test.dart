import 'package:flutter_test/flutter_test.dart';
import 'package:student_manager/utils/validators.dart';

void main() {
  group('Validators.name', () {
    test('rejects empty and whitespace-only', () {
      expect(Validators.name(null), isNotNull);
      expect(Validators.name(''), isNotNull);
      expect(Validators.name('   '), isNotNull);
    });

    test('rejects too short, digits and symbols', () {
      expect(Validators.name('A'), isNotNull);
      expect(Validators.name('Ahmad123'), isNotNull);
      expect(Validators.name('@li'), isNotNull);
    });

    test('accepts normal names', () {
      expect(Validators.name('Ahmad'), isNull);
      expect(Validators.name("Nur Aisha O'Neil-Tan"), isNull);
      expect(Validators.name('Zoë'), isNull);
    });
  });

  group('Validators.course', () {
    test('requires a value', () {
      expect(Validators.course(null), isNotNull);
      expect(Validators.course(''), isNotNull);
      expect(Validators.course('Computer Science'), isNull);
    });
  });

  group('Validators.age', () {
    test('rejects empty and non-numeric', () {
      expect(Validators.age(''), isNotNull);
      expect(Validators.age('abc'), isNotNull);
      expect(Validators.age('20.5'), isNotNull);
    });

    test('enforces the allowed range', () {
      expect(Validators.age('15'), isNotNull);
      expect(Validators.age('16'), isNull);
      expect(Validators.age('100'), isNull);
      expect(Validators.age('101'), isNotNull);
    });
  });
}
