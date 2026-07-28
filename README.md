# EduEval Manager

A cross-platform (Android-first, iOS-ready) Flutter app for teachers and
academic administrators to create, manage, and monitor exams, assessments,
tests, quizzes, and assignments — the **Exams, Assessments and Tests
Module**.

## Getting started

This archive contains only the Dart/Flutter source (`lib/`), `pubspec.yaml`,
and `analysis_options.yaml` — it was generated without access to the Flutter
SDK, so the native `android/` and `ios/` platform folders are not included.
To run it:

```bash
# 1. Unzip this project into an empty folder, e.g. edueval_manager/
cd edueval_manager

# 2. Generate the missing android/ and ios/ platform folders.
#    This will NOT overwrite your existing lib/ or pubspec.yaml.
flutter create --platforms=android,ios --project-name edueval_manager .

# 3. Install dependencies.
flutter pub get

# 4. Run on a connected device or emulator (Android is the first priority).
flutter run
```

### Demo login

- Email: `admin@edueval.com`
- Password: `admin123`

On first launch, three demo assessments are seeded into the local SQLite
database automatically (only once, tracked via `SharedPreferences`).

## Architecture

Clean Architecture + Repository Pattern, with Riverpod for state management
and GoRouter for navigation:

```
lib/
  core/            # constants, Material 3 theme, status-calculation utils
  data/            # SQLite (sqflite) schema + AssessmentModel + repository impl
  domain/          # Assessment entity + AssessmentRepository contract
  presentation/
    providers/     # Riverpod providers (auth, theme, assessments, dashboard stats)
    screens/       # login, dashboard, assessments, create/edit, details, profile
    widgets/       # AssessmentCard, StatusBadge, AssessmentForm, CustomTextField, ...
  routing/         # GoRouter config + bottom-nav shell
  main.dart
```

### Key design decisions

- **Status is never stored** — `Assessment.liveStatus` (and the reusable
  `calculateAssessmentStatus()` function) always derives Scheduled /
  In Progress / Completed from the current time vs. the assessment's
  start/end, so it's recalculated fresh every time the Dashboard,
  Assessments list, or Details screen renders.
- **Offline-first** — all data lives in local SQLite via `sqflite`; there is
  no network dependency anywhere in the app.
- **Single source of truth** — `AssessmentListNotifier` (an `AsyncNotifier`)
  owns the full assessment list; Create/Edit/Delete all go through it, so
  the Dashboard stats and Assessments list refresh automatically.
- **Light/Dark mode** — fully theme via `ColorScheme.fromSeed` in
  `core/theme/app_theme.dart`; no hardcoded colors in screens/widgets.

## Extending later

The architecture is intentionally set up so new modules (Student
Management, Teacher Management, Grade Management, PDF reports, Firebase
sync, etc.) can be added as new `data/`, `domain/`, and
`presentation/screens/` slices without touching the Assessments module.
