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
    gender.dart            # Gender enum (Male/Female/Other)
    auth_state.dart         # AuthState enum for auth lifecycle
    request_state.dart      # RequestState enum (idle/loading/success/error) for API calls
  models/
    user_model.dart
    subject_model.dart      # + static SubjectRepository
    course_model.dart       # Course model, maps to/from JSONPlaceholder's /posts shape
  utils/
    validators.dart         # Reusable, UI-independent Validators class
  services/
    course_api_service.dart # REST API layer (GET/POST/PUT/DELETE) — no UI/state code
  controllers/
    auth_controller.dart        # Registration/login/logout/session logic
    navigation_controller.dart  # Centralized navigation logic
    course_controller.dart      # CRUD state management, calls CourseApiService
  screens/
    registration_screen.dart
    login_screen.dart
    dashboard_screen.dart
    detail_screen.dart
    course_list_screen.dart # Read (GET) + Delete, loading/error/empty states
    course_form_screen.dart # Create (POST) & Update (PUT), pre-filled on edit
  main.dart
test/
  validators_test.dart      # Unit tests for the Validator class
  course_model_test.dart    # Unit tests for Course JSON (de)serialization
```

## Course API Integration (CRUD)

This branch (`feature/course-api-integration`) extends the app with a
"Courses (Live API)" feature reachable from the **Dashboard screen**,
implementing full CRUD against a real REST API.

### API used

**[JSONPlaceholder](https://jsonplaceholder.typicode.com/)** — a free fake
REST API for testing/prototyping.

- Official guide followed: <https://jsonplaceholder.typicode.com/guide>
- Resource used: `/posts` (JSONPlaceholder has no dedicated "courses"
  resource, so — per the standard approach for this API — `/posts` is
  reused and its fields are relabelled for our domain in
  `lib/models/course_model.dart`):

  | JSONPlaceholder `Post` field | Course field   |
  |-------------------------------|---------------|
  | `id`                          | `id`           |
  | `userId`                      | `instructorId` |
  | `title`                       | `title`        |
  | `body`                        | `description`  |

- Endpoints:
  - `GET /posts?_limit=12` — fetch course list
  - `POST /posts` — create a course
  - `PUT /posts/:id` — update a course
  - `DELETE /posts/:id` — delete a course

> **Important, documented JSONPlaceholder behavior:** it's a mock API —
> POST/PUT/DELETE requests return a realistic, correctly-shaped response
> (e.g. a new post gets `id: 101`), but nothing is actually persisted on
> the server. A subsequent GET will not include your writes. To make the
> CRUD feature feel real despite this, `CourseController` updates its
> local in-memory list immediately after each successful write (add/edit/
> delete), rather than re-fetching from the API. This is called out
> directly in the code comments in `course_api_service.dart` and
> `course_controller.dart`.

### Architecture / separation of concerns

- **`CourseApiService`** (`lib/services/course_api_service.dart`) — the
  only file that talks HTTP. Builds requests, parses responses, and
  throws a typed `CourseApiException` on failure. Contains no UI or
  state-management code.
- **`CourseController`** (`lib/controllers/course_controller.dart`) — a
  `ChangeNotifier` that calls `CourseApiService`, tracks `RequestState`
  (`idle` / `loading` / `success` / `error`), holds the current course
  list, and exposes simple methods (`loadCourses`, `addCourse`,
  `updateCourse`, `deleteCourse`) for screens to call.
- **Screens** (`course_list_screen.dart`, `course_form_screen.dart`) —
  purely presentational: they render whatever state the controller is
  in (spinner while loading, retry view on error, list/empty state on
  success) and never call the API directly.

### State handling

- **Loading** — spinner shown on first load; subsequent refreshes use
  `RefreshIndicator` (pull-to-refresh) without hiding existing data.
- **Success** — course list renders; an empty state is shown if there
  are zero courses.
- **Error** — a retry view is shown (or a snackbar, for add/edit/delete
  actions) with the message from `CourseApiException`.
- Per-row mutation state — while an individual course is being
  updated/deleted, that row shows a small inline spinner instead of
  blocking the whole screen.

### Screenshots

_Add screenshots here after running the app locally, e.g.:_

```
docs/screenshots/course-list.png
docs/screenshots/course-list-loading.png
docs/screenshots/course-list-error.png
docs/screenshots/add-course.png
docs/screenshots/edit-course.png
docs/screenshots/delete-confirmation.png
```

| Course List | Add Course | Edit Course |
|---|---|---|
| ![Course List](docs/screenshots/course-list.png) | ![Add Course](docs/screenshots/add-course.png) | ![Edit Course](docs/screenshots/edit-course.png) |

### Branch

All work for this feature is on: **`feature/course-api-integration`**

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
4. **Android only:** the Course API feature needs internet access. Confirm
   `android/app/src/main/AndroidManifest.xml` includes:
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   ```
   (placed as a direct child of `<manifest>`, outside `<application>`).
   Current `flutter create` templates add this by default, but it's worth
   double-checking if API calls fail only on Android.
5. Run the app:
   ```bash
   flutter run
   ```
6. Run tests:
   ```bash
   flutter test
   ```

## Git Workflow (integrating into your existing repo)

This zip contains the full project (including the earlier auth/dashboard
work plus this CRUD extension) so it's easy to drop into your existing
GitHub repository on the required branch:

```bash
# From inside your existing local clone of the repo:
git checkout main            # or your existing base branch
git pull
git checkout -b feature/course-api-integration

# Copy the new/changed files from this zip into your repo, e.g.:
#   lib/enums/request_state.dart
#   lib/models/course_model.dart
#   lib/services/course_api_service.dart
#   lib/controllers/course_controller.dart
#   lib/screens/course_list_screen.dart
#   lib/screens/course_form_screen.dart
#   (updated) lib/controllers/navigation_controller.dart
#   (updated) lib/screens/dashboard_screen.dart
#   (updated) pubspec.yaml  (adds the `http` dependency)
#   (updated) README.md
#   test/course_model_test.dart

flutter pub get
git add .
git commit -m "Integrate JSONPlaceholder REST API with full CRUD for courses"
git push -u origin feature/course-api-integration
```

Then open a PR from `feature/course-api-integration` into your base branch
if your grader expects one, or simply submit the pushed branch link.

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
