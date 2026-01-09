# PlotTwist

Swipe-to-discover movies with TMDB, save favorites, and filter/sort your list.

## Tech Stack

- Flutter + Dart
- BLoC for state management
- Dio for networking
- SQLite via `sqflite`
- TMDB API

## Setup

1) Install Flutter (see https://docs.flutter.dev/get-started/install).
2) Copy the env template and add your TMDB key:
```
cp .env.example .env
```
3) Set `TMDB_API_KEY` in `.env`.  
Optional: `TMDB_ENABLE_ALICE=true` to enable the in-app network inspector.

## Run

```
flutter pub get
flutter run
```

## Tests

```
flutter test
```

## Git Hooks

Hooks live in `.githooks`. Configure Git to use them:

```
git config core.hooksPath .githooks
```

Pre-commit runs formatting + analyze. Pre-push runs tests.

## Notes

- `.env` is gitignored. Keep `.env.example` updated.
- When `TMDB_ENABLE_ALICE=true`, the app shows a persistent notification that
  opens the Alice inspector.
