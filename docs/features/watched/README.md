# Feature: Watched Section

- Status: Draft
- Owner: User
- Last updated: 2024-05-23

## Overview
A new screen to keep track of movies the user has already watched. It provides a convenient way to move movies from the "Saved" list to the "Watched" list using a swipe left to right gesture.

## Goals
- Allow users to mark saved movies as "watched".
- View a list of watched movies.
- Separate "Saved" (watch later) from "Watched" (history).

## Non-goals
- Social sharing of watched movies.
- Detailed reviews/ratings (simple rating might be kept).

## User flow
1) **Mark as Watched**: On the Saved Movies screen, user swipes a movie card from **Left to Right**. Keep delete on **Right to Left** (with confirmation).
2) **Feedback**: After the swipe gesture completes, remove the movie from the Saved list and add it to the Watched list. A snackbar confirms the action.
3) **View Watched**: User navigates to the "Watched" screen from the dashboard, which will now have 3 menus in order: Discover, Saved, Watched.
4) **Unwatch**: On the Watched Movies screen, user swipes a movie card from **Right to Left** and confirms to move it back to Saved. The card is removed from Watched and reappears in Saved.

## Screens
- **Saved Movies Screen** (Update): Add background for Left-to-Right swipe (Green color, "Watched" icon).
- **Watched Movies Screen**: Lists movies marked as watched. Similar layout to Saved Movies, including genre filter and sort controls (name/year/rating with ascending/descending toggle).
- **Dashboard** (Update): Add a third menu entry for Watched Movies (menu order: Discover, Saved, Watched).

## Data sources
- Local: SQLite via `sqflite`. Use separate list tables for `saved_movies`,
  `watched_movies`, and `discarded_movies`, with shared metadata in `movies`.
  Watched membership is tracked in `watched_movies`.
- Remote: Sync with TMDB if account features are enabled (future).

## Architecture
- **Presentation**: 
    - Update `SavedMoviesScreen` `Dismissible` to handle `startToEnd` for watched and `endToStart` for delete with confirmation; use `confirmDismiss` or a reload on success so removal happens after the gesture completes and the write succeeds.
    - `SavedMoviesBloc`: Add `MarkMovieAsWatched` event to update status and remove the item from the saved list; auto-refresh after a successful unwatch so items reappear when returning to Saved.
    - Create `WatchedMoviesScreen` and `WatchedMoviesBloc` with filter/sort controls matching Saved Movies; auto-refresh the watched list after a successful mark or unwatch.
    - Add an unwatch swipe on `WatchedMoviesScreen` (`endToStart`) with confirmation.
- **Domain**: 
    - UseCase: `MarkMovieAsWatched(id)` moves from `saved_movies` to `watched_movies`.
    - UseCase: `GetWatchedMovies()` reads from `watched_movies`.
    - UseCase: `MarkMovieAsSaved(id)` (or `UnwatchMovie(id)`) moves from `watched_movies` to `saved_movies`.
- **Data**: 
    - Update `MovieRepository` with methods to move movies between list tables and fetch watched movies.
    - Update Local Data Source to persist list table changes.

## Dependencies
- None (uses existing packages).

## State management
- `SavedMoviesBloc` handles the removal from the saved list and auto-refreshes after unwatch updates.
- `WatchedMoviesBloc` handles the loading of the watched list and auto-refreshes after updates.

## Error handling
- Database write failure: Show a regular snackbar "Failed to mark as watched". Use `confirmDismiss` (or re-fetch) to prevent UI from drifting if the write fails.
- Database write failure on unwatch: Show a regular snackbar "Failed to move back to saved". Revert UI state.

## Performance considerations
- List pagination if the watched list grows very large.

## Security/Privacy
- Local data only. No privacy concerns.

## Analytics/telemetry
- Event: `movie_marked_watched` (id, title).

## Discovery impact
- Movies in `saved_movies`, `watched_movies`, or `discarded_movies` must be excluded from discovery results (no repeats).
