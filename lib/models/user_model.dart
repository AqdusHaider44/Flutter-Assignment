import '../enums/gender.dart';

/// Simple data model representing a registered/authenticated user.
///
/// Note: for a real production app the [password] would never be kept
/// in plain text in memory/storage. Since this project is a local demo
/// with no backend, a lightweight in-memory + SharedPreferences store
/// is used purely to satisfy the "persist session" requirement.
class UserModel {
  final String firstName;
  final String lastName;
  final String email;
  final Gender gender;
  final String password;

  UserModel({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.gender,
    required this.password,
  });

  String get fullName => '$firstName $lastName';

  Map<String, dynamic> toMap() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'gender': gender.label,
      'password': password,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      firstName: map['firstName'] as String,
      lastName: map['lastName'] as String,
      email: map['email'] as String,
      gender: GenderExtension.fromLabel(map['gender'] as String),
      password: map['password'] as String,
    );
  }
}
