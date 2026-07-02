/// Enum representing gender selection options used in the
/// Registration Screen dropdown.
enum Gender {
  male,
  female,
  other,
}

/// Extension to provide a human readable label for each [Gender] value
/// and to support parsing back from a stored string (e.g. SharedPreferences).
extension GenderExtension on Gender {
  String get label {
    switch (this) {
      case Gender.male:
        return 'Male';
      case Gender.female:
        return 'Female';
      case Gender.other:
        return 'Other';
    }
  }

  static Gender fromLabel(String label) {
    return Gender.values.firstWhere(
      (g) => g.label.toLowerCase() == label.toLowerCase(),
      orElse: () => Gender.other,
    );
  }
}
