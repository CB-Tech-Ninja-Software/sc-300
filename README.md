# SC-300 Prep

SC-300 Prep is a study app for the Microsoft Certified: Identity and Access Administrator Associate (SC-300) exam. It bundles practice questions, flashcards, mock exams, scenario walkthroughs, and reference notes covering all four skill domains of the exam, and tracks your progress with XP, streaks, and badges to keep studying consistent. This is an independent study aid; it is not affiliated with or endorsed by Microsoft.

## Key Features

- **Weighted Quiz Mode** — practice questions selected with equal (25%) weighting across the four SC-300 skill domains, each with an explanation after answering.
- **Flashcards & Spaced Repetition** — a Leitner 3-box system ("Still Shaky", "Reviewing", "Mastered") that prioritizes cards you get wrong when picking review sessions.
- **Mock Exam** — a 60-question, 100-minute timed exam with a hard sequential lock (no going back), a 70% passing threshold, and a per-domain score breakdown plus exam history.
- **Scenario Walkthroughs** — step-by-step practical configuration and troubleshooting scenarios.
- **Reference Library** — browsable summary notes organized by domain and topic.
- **Progress Dashboard** — domain mastery, XP, level, daily streak, and earned badges.
- **Day-of-Exam Checklist** — a pre-exam checklist (system test, ID, workspace, and more).
- **Gamification** — XP for correct answers, reviews, scenarios, and mock exams; levels at 100 XP each; daily streaks; and unlockable badges.

All study content ships with the app as local JSON data (questions, flashcards, scenarios, reference notes) and is stored in a local SQLite database on first launch.

## Build & Run

Requires the [Flutter SDK](https://docs.flutter.dev/get-started/install).

```sh
flutter pub get
flutter run
```

Desktop platforms (Windows, Linux) use `sqflite_common_ffi` for the local database; mobile platforms use the standard `sqflite` plugin. A Windows build script is also available at `scripts/build-windows.ps1`.

## Running Tests

```sh
flutter test
```

## Project Layout

- `lib/` — app source: `screens/` (UI), `core/` (models, services, database, constants), `theme/`, `widgets/`, and `main.dart`
- `assets/data/` — seed content JSON (questions, flashcards, scenarios, reference notes)
- `test/` — unit and widget tests
- `android/`, `ios/`, `macos/`, `windows/`, `linux/`, `web/` — platform runner projects
- `scripts/` — build scripts
- `reference/` — exam study guide notes

## Privacy

The app is fully offline: it makes no network calls, has no accounts, and collects no analytics or telemetry. All progress data (attempts, flashcard reviews, mock exams, XP, streaks) is stored only in a local SQLite database on your device.
