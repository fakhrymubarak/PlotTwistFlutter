# Feature: Custom Sort Order

- Status: Draft
- Owner: User
- Last updated: 2026-01-09

## Overview
Add a "Custom order" sort option to the Saved and Watched lists so users can
manually arrange items. Reordering is enabled only when the selected sort is
"Custom order"; other sort modes keep the list fixed.

## Goals
- Add a "Custom order" sort option to Saved and Watched lists.
- Allow long-press drag to reorder items when "Custom order" is active.
- Persist the custom order so it is retained across app restarts.

## Non-goals
- Custom ordering for the discovery feed.
- Cross-device syncing of custom order.

## User flow
1) **Select sort**: User chooses "Custom order" in the sort dropdown.
2) **Reorder**: User long-presses a list item and drags it to a new position (only when "Custom order" is selected).
3) **Persist**: The list updates immediately and the new order is saved locally.
4) **Switch sort**: If user selects another sort option, long-press reordering is disabled and does nothing.
5) **Return to custom**: Switching back to "Custom order" restores the saved order.

## Screens
- **Saved Movies Screen** (Update): Add "Custom order" to sort options; enable long-press reordering only when selected.
- **Watched Movies Screen** (Update): Same behavior as Saved Movies.

## Data sources
- Local: SQLite via `sqflite` with list tables:
  - `saved_movies` includes `custom_sort_index`.
  - `watched_movies` includes `custom_sort_index`.
  - When moving between lists, set the new index to the end of the target list.
- Remote: None.

## Architecture
- **Presentation**:
  - Update sort controls to include "Custom order".
  - Use a reorderable list widget (e.g., `ReorderableListView` or sliver variant)
    only when custom order is selected; disable long-press and drag handles otherwise.
  - Emit reorder events with the old/new indices for the active list.
- **Domain**:
  - UseCase: `ReorderSavedMovies(oldIndex, newIndex)`.
  - UseCase: `ReorderWatchedMovies(oldIndex, newIndex)`.
  - UseCase: `GetSavedMovies(sort: customOrder)` and `GetWatchedMovies(sort: customOrder)`
    read by the list table `custom_sort_index` when selected.
- **Data**:
  - Update repository to persist custom order updates in a single transaction.
  - Update local data source to read/write list table `custom_sort_index` values.

## Dependencies
- None (uses existing packages).

## State management
- `SavedMoviesBloc` and `WatchedMoviesBloc` handle reorder events and update state.
- When non-custom sort is selected, reorder actions are ignored/disabled in UI.

## Error handling
- If persistence fails, show a regular snackbar "Failed to save order" and reload
  the list from storage.

## Performance considerations
- Use batched updates for reorder persistence to avoid multiple writes per drag.

## Security/Privacy
- Local data only. No privacy concerns.

## Analytics/telemetry
- Event: `movies_reordered` (list_type, item_id, from_index, to_index).

## Testing plan
- Unit: reorder use cases update indices correctly and persist order.
- Widget: reordering is enabled only when "Custom order" is selected.
- Integration: order persists after app restart.

## Rollout/flags
- No feature flag.

## Open questions
- Should custom order be reset on bulk actions (e.g., clear all saved)?
