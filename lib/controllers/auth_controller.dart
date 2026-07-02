import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../enums/auth_state.dart';
import '../enums/gender.dart';
import '../models/user_model.dart';

/// Controller responsible for all authentication-related business logic:
/// registration, login, logout, credential validation, and persisting a
/// "remember me" session across app restarts.
///
/// Extends [ChangeNotifier] so screens can listen for [state] changes and
/// rebuild reactively instead of embedding this logic directly in the UI.
class AuthController extends ChangeNotifier {
  AuthState _state = AuthState.unauthenticated;
  UserModel? _currentUser;
  String? _errorMessage;

  AuthState get state => _state;
  UserModel? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;

  // In-memory "database" of registered users. In a real app this would
  // be a backend/API call. Kept static so it survives across controller
  // instances during the app session.
  static final Map<String, UserModel> _registeredUsers = {};

  static const _prefsKeyRememberedEmail = 'remembered_email';
  static const _prefsKeyIsLoggedIn = 'is_logged_in';

  /// Attempts to restore a previously "remembered" session on app start.
  /// Returns the restored [UserModel] if one exists, otherwise null.
  Future<UserModel?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_prefsKeyIsLoggedIn) ?? false;
    final email = prefs.getString(_prefsKeyRememberedEmail);

    if (isLoggedIn && email != null && _registeredUsers.containsKey(email)) {
      _currentUser = _registeredUsers[email];
      _state = AuthState.authenticated;
      notifyListeners();
      return _currentUser;
    }
    return null;
  }

  /// Registers a new user after validating uniqueness of the email.
  /// Returns true on success, false otherwise (see [errorMessage]).
  Future<bool> register({
    required String firstName,
    required String lastName,
    required String email,
    required Gender gender,
    required String password,
  }) async {
    _state = AuthState.registering;
    notifyListeners();

    // Simulate a small async delay as if calling a backend service.
    await Future.delayed(const Duration(milliseconds: 400));

    final normalizedEmail = email.trim().toLowerCase();

    if (_registeredUsers.containsKey(normalizedEmail)) {
      _errorMessage = 'An account with this email already exists';
      _state = AuthState.error;
      notifyListeners();
      return false;
    }

    final user = UserModel(
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      email: normalizedEmail,
      gender: gender,
      password: password,
    );

    _registeredUsers[normalizedEmail] = user;
    _state = AuthState.registrationSuccess;
    _errorMessage = null;
    notifyListeners();
    return true;
  }

  /// Attempts to log a user in with the given credentials.
  /// If [rememberMe] is true, persists the session so it survives app
  /// restarts.
  Future<bool> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    _state = AuthState.authenticating;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 400));

    final normalizedEmail = email.trim().toLowerCase();
    final user = _registeredUsers[normalizedEmail];

    if (user == null || user.password != password) {
      _errorMessage = 'Invalid email or password';
      _state = AuthState.error;
      notifyListeners();
      return false;
    }

    _currentUser = user;
    _state = AuthState.authenticated;
    _errorMessage = null;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    if (rememberMe) {
      await prefs.setBool(_prefsKeyIsLoggedIn, true);
      await prefs.setString(_prefsKeyRememberedEmail, normalizedEmail);
    } else {
      await prefs.remove(_prefsKeyIsLoggedIn);
      await prefs.remove(_prefsKeyRememberedEmail);
    }

    return true;
  }

  /// Logs the current user out and clears any persisted session.
  Future<void> logout() async {
    _currentUser = null;
    _state = AuthState.unauthenticated;
    _errorMessage = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKeyIsLoggedIn);
    await prefs.remove(_prefsKeyRememberedEmail);

    notifyListeners();
  }

  /// Convenience helper for demo/testing so the app is usable immediately
  /// without manually registering first. Seeds one demo account.
  void seedDemoAccountIfEmpty() {
    if (_registeredUsers.isEmpty) {
      const demoEmail = 'demo@student.edu';
      _registeredUsers[demoEmail] = UserModel(
        firstName: 'Aqdus',
        lastName: 'Haider',
        email: demoEmail,
        gender: Gender.male,
        password: 'Demo@123',
      );
    }
  }
}
