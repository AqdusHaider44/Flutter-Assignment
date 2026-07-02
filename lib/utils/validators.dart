/// Reusable, UI-independent validation logic.
///
/// This class is intentionally kept free of any Flutter widget imports so
/// it can be unit-tested in isolation and reused across any screen/form
/// in the app (Registration, Login, etc.). Each method returns `null`
/// when the input is valid, or a human-readable error message otherwise -
/// matching the signature expected by [TextFormField.validator].
class Validators {
  Validators._(); // prevent instantiation, static-only utility class

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9.a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  // At least 1 uppercase letter and 1 special character, min 6 chars.
  static final RegExp _uppercaseRegex = RegExp(r'[A-Z]');
  static final RegExp _specialCharRegex =
      RegExp(r'''[!@#$%^&*()_+\-=\[\]{};:"\\|,.<>\/?]''');

  /// Validates that a required field is not empty (after trimming).
  static String? validateEmpty(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validates email format.
  static String? validateEmail(String? value) {
    final emptyCheck = validateEmpty(value, 'Email');
    if (emptyCheck != null) return emptyCheck;

    if (!_emailRegex.hasMatch(value!.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  /// Validates password strength according to the app's security rules:
  /// - Minimum 6 characters
  /// - At least 1 uppercase letter
  /// - At least 1 special character
  static String? validatePassword(String? value) {
    final emptyCheck = validateEmpty(value, 'Password');
    if (emptyCheck != null) return emptyCheck;

    if (value!.length < 6) {
      return 'Password must be at least 6 characters';
    }
    if (!_uppercaseRegex.hasMatch(value)) {
      return 'Password must contain at least 1 uppercase letter';
    }
    if (!_specialCharRegex.hasMatch(value)) {
      return 'Password must contain at least 1 special character';
    }
    return null;
  }

  /// Validates that the confirm-password field matches the original
  /// password.
  static String? validateConfirmPassword(String? value, String password) {
    final emptyCheck = validateEmpty(value, 'Confirm password');
    if (emptyCheck != null) return emptyCheck;

    if (value != password) {
      return 'Passwords do not match';
    }
    return null;
  }

  /// Validates a plain name field (first name / last name): required,
  /// letters/spaces/hyphens only.
  static String? validateName(String? value, String fieldName) {
    final emptyCheck = validateEmpty(value, fieldName);
    if (emptyCheck != null) return emptyCheck;

    final nameRegex = RegExp(r"^[a-zA-Z\s\-']+$");
    if (!nameRegex.hasMatch(value!.trim())) {
      return '$fieldName can only contain letters';
    }
    return null;
  }

  /// Returns true if the password satisfies all strength rules
  /// (used for real-time UI hints, e.g. checklist ticks).
  static bool hasMinLength(String value) => value.length >= 6;
  static bool hasUppercase(String value) => _uppercaseRegex.hasMatch(value);
  static bool hasSpecialChar(String value) =>
      _specialCharRegex.hasMatch(value);
}
