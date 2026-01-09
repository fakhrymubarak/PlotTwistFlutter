# Feature: List Tables for Saved/Watched/Discarded

- Status: Draft
- Owner: User
- Last updated: 09/01/2026

## Overview
Restructure local storage to use separate list tables for Saved, Watched, and
Discarded movies while keeping a single `movies` table for metadata. This avoids
duplicate movie data and keeps list membership explicit and queryable.

## Goals
- Store movie metadata once in `movies`.
- Track list membership in `saved_movies`, `watched_movies`, and
  `discarded_movies` tables.
- Preserve the no-repeats rule by excluding any movie present in any list table.
- Keep the database version at 1 during development; it is acceptable to wipe
  local dev data when this schema change lands.

## Non-goals
- Remote syncing of list membership.
- Schema migrations for existing production data.

## User flow
1) **Save**: Swiping right on Discover inserts into `movies` (if needed) and
   adds a row to `saved_movies`.
2) **Discard**: Swiping left inserts into `movies` (if needed) and adds a row to
   `discarded_movies`.
3) **Watch**: Swiping right in Saved removes the row from `saved_movies` and
   inserts into `watched_movies`.
4) **Unwatch**: Swiping left in Watched removes the row from `watched_movies`
   and inserts into `saved_movies`.

## Screens
- No new screens. Data model update only.

## Data sources
- Local: SQLite via `sqflite` with 4 tables and foreign key relations.
  - `movies` (metadata)
    - `id` INTEGER PRIMARY KEY
    - `title` TEXT
    - `poster_path` TEXT
    - `overview` TEXT
    - `vote_average` REAL
    - `vote_count` INTEGER
    - `genre_ids` TEXT
    - `release_date` TEXT
  - `saved_movies`
    - `movie_id` INTEGER PRIMARY KEY REFERENCES `movies`(`id`)
    - `saved_at` INTEGER
    - `custom_sort_index` INTEGER
  - `watched_movies`
    - `movie_id` INTEGER PRIMARY KEY REFERENCES `movies`(`id`)
    - `watched_at` INTEGER
    - `custom_sort_index` INTEGER
  - `discarded_movies`
    - `movie_id` INTEGER PRIMARY KEY REFERENCES `movies`(`id`)
    - `discarded_at` INTEGER
  - `genres`
    - `id` INTEGER PRIMARY KEY
    - `name` TEXT
    - `updated_at` INTEGER
- Remote: None.

## Architecture
- **Presentation**:
  - No UI changes required for table split; existing flows call the same use
    cases, which now target the new tables.
- **Domain**:
  - UseCase: `SaveMovie(movie)` inserts into `saved_movies`.
  - UseCase: `DiscardMovie(movie)` inserts into `discarded_movies`.
  - UseCase: `MarkMovieAsWatched(id)` moves from `saved_movies` to
    `watched_movies` in a single transaction.
  - UseCase: `MarkMovieAsSaved(id)` (unwatch) moves from `watched_movies` to
    `saved_movies` in a single transaction.
  - UseCase: `GetSavedMovies()` and `GetWatchedMovies()` join against `movies`.
  - UseCase: `GetUnseenMovies()` filters out any movie present in any list
    table.
  - UseCase: `GetGenres()` reads from local cache and refreshes from TMDB when
    `updated_at` is older than 7 days.
- **Data**:
  - Repositories handle joins and list transitions in a single transaction; list
    moves must be atomic (delete + insert together).
  - Local data source exposes CRUD per list table and bulk fetch of seen IDs
    from the union of list tables.
  - Genre cache uses upsert and updates `updated_at` on refresh.

## Dependencies
- None (uses existing packages).

## State management
- No changes to BLoC ownership; list updates still emit updated lists after
  table operations.

## Error handling
- If a move fails, show a regular snackbar (e.g., "Failed to move movie") and
  reload the affected list from storage.

## Performance considerations
- Add indexes on `movie_id` for each list table (implicit via PRIMARY KEY).
- Use batched writes inside a single transaction for moves.

## Security/Privacy
- Local data only. No privacy concerns.

## Analytics/telemetry
- Event: `movie_saved`, `movie_watched`, `movie_discarded`, `movie_unwatched`.

## Testing plan
- Unit: repository moves update tables correctly and keep metadata intact.
- Unit: unseen query excludes movie IDs from all three list tables.
- Widget: list transitions update UI on success and rollback on failure.

## Rollout/flags
- No feature flag. Database version remains 1 during development.

## Open questions
- None. Foreign keys must be enforced at runtime (`PRAGMA foreign_keys = ON`).
