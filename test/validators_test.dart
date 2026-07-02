import 'package:flutter_test/flutter_test.dart';
import 'package:student_portal_app/utils/validators.dart';

void main() {
  group('Validators.validateEmail', () {
    test('rejects empty email', () {
      expect(Validators.validateEmail(''), isNotNull);
    });
    test('rejects malformed email', () {
      expect(Validators.validateEmail('not-an-email'), isNotNull);
    });
    test('accepts valid email', () {
      expect(Validators.validateEmail('student@university.edu'), isNull);
    });
  });

  group('Validators.validatePassword', () {
    test('rejects short password', () {
      expect(Validators.validatePassword('Ab@1'), isNotNull);
    });
    test('rejects password without uppercase', () {
      expect(Validators.validatePassword('abcdef@1'), isNotNull);
    });
    test('rejects password without special character', () {
      expect(Validators.validatePassword('Abcdef1'), isNotNull);
    });
    test('accepts strong password', () {
      expect(Validators.validatePassword('Abcdef@1'), isNull);
    });
  });

  group('Validators.validateConfirmPassword', () {
    test('rejects mismatched passwords', () {
      expect(
        Validators.validateConfirmPassword('Abc@123', 'Abc@124'),
        isNotNull,
      );
    });
    test('accepts matching passwords', () {
      expect(
        Validators.validateConfirmPassword('Abc@123', 'Abc@123'),
        isNull,
      );
    });
  });

  group('Validators.validateEmpty', () {
    test('rejects empty/whitespace-only value', () {
      expect(Validators.validateEmpty('   ', 'Field'), isNotNull);
    });
    test('accepts non-empty value', () {
      expect(Validators.validateEmpty('value', 'Field'), isNull);
    });
  });
}
