# PlotTwist

Swipe-to-discover movies with TMDB, save favorites, and filter/sort your list.

## Features

- Swipe discovery with no repeats; cards show rating, vote count, genres and overview.
- Saved list with swipe-to-delete confirmation, genre filtering and sorting.
- Watched list and profile screen.
- TMDB login required (the app is gated behind authentication). Logging out
  clears local data.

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
3) Set `TMDB_READ_ACCESS_TOKEN` in `.env` (TMDB v4 read access token). You also
   need a TMDB account to log in to the app.

Optional variables:
- `TMDB_LOG_NETWORK=true` to log network calls.
- `TMDB_ENABLE_ALICE=true` to enable the in-app network inspector.
- `TMDB_GENRE_CACHE_DAYS` (default `7`) to set how long the genre list is cached.

## Architecture

Clean Architecture with feature-based folders under `lib/features/`
(`auth`, `discovery`, `saved`, `watched`, `profile`). Each feature has
presentation (BLoC), domain (entities/use cases) and data
(datasources/repositories) layers. See `docs/TECH_DOC.md` for the technical
design and `docs/adr/` for decisions.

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
