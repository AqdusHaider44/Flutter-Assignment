# Student Portal App (Flutter)

A Flutter application with Registration, Login, Dashboard, and Subject Detail
screens, built with a clean separation of UI, validation, and business logic.

## Features

- **Registration Screen** — first name, last name, email, gender (dropdown),
  password + confirm password, real-time validation, submit disabled until
  the form is valid, success message + navigation to Login on success.
- **Login Screen** — email format validation, show/hide password toggle,
  "Remember Me" checkbox with session persistence across app restarts
  (via `shared_preferences`), navigates to Dashboard with user data on success.
- **Dashboard Screen** — user name + avatar placeholder, dynamic subject
  list (Mobile App Development, Software Re-engineering, MIS), tap-to-navigate
  to Detail screen, logout button.
- **Detail Screen** — subject name header, banner placeholder, description,
  and schedule details, all passed from the Dashboard.

## Architecture

```
lib/
  enums/
    gender.dart          # Gender enum (Male/Female/Other)
    auth_state.dart       # AuthState enum for auth lifecycle
  models/
    user_model.dart
    subject_model.dart    # + static SubjectRepository
  utils/
    validators.dart       # Reusable, UI-independent Validators class
  controllers/
    auth_controller.dart        # Registration/login/logout/session logic
    navigation_controller.dart  # Centralized navigation logic
  screens/
    registration_screen.dart
    login_screen.dart
    dashboard_screen.dart
    detail_screen.dart
  main.dart
test/
  validators_test.dart    # Unit tests for the Validator class
```

- **Validator class** (`lib/utils/validators.dart`): pure Dart, no Flutter
  widget dependencies, so it's fully unit-testable and reusable by any form
  in the app. Covers email, password strength (6+ chars, 1 uppercase, 1
  special character), confirm-password match, and empty-field checks.
- **Enums**: `Gender` for registration selection, `AuthState` for the
  authentication lifecycle (unauthenticated / authenticating / authenticated
  / registering / registrationSuccess / error).
- **Controller layer**: `AuthController` (extends `ChangeNotifier`) owns all
  authentication business logic and session persistence; `NavigationController`
  centralizes route/navigation logic so screens stay focused on presentation.

## Getting Started

This zip contains the `lib/`, `test/`, and `pubspec.yaml` for the app. Because
platform folders (`android/`, `ios/`, `web/`, etc.) are large, auto-generated,
and machine-specific, they aren't included — generate them locally with the
Flutter SDK, then this project's code drops right in:

1. Install the [Flutter SDK](https://docs.flutter.dev/get-started/install) if
   you don't already have it, and confirm your setup with `flutter doctor`.
2. Unzip this project, `cd` into the folder, then scaffold platform folders
   in place:
   ```bash
   flutter create --project-name student_portal_app --org com.example .
   ```
   This adds `android/`, `ios/`, `web/`, etc. without touching the `lib/`,
   `test/`, or `pubspec.yaml` you already have (confirm overwrite prompts
   are declined for those, if asked).
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Run the app:
   ```bash
   flutter run
   ```
5. Run tests:
   ```bash
   flutter test
   ```

## Demo Account

A demo account is auto-seeded on first launch so you can log in immediately
without registering:

- Email: `demo@student.edu`
- Password: `Demo@123`

You can also register a brand new account from the Registration screen —
newly registered accounts are stored in-memory for the current app session
(there is no backend in this project).

## Notes

- Data (users) is stored in-memory only; there's no real backend/API. Only
  the "Remember Me" logged-in session (email) persists across restarts, via
  `shared_preferences`, satisfying the basic session-persistence requirement.
- Password security rule: minimum 6 characters, at least 1 uppercase letter,
  at least 1 special character.
