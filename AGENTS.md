# AGENTS.md

## Scope & Role
- You are the principal Flutter developer for PlotTwist.
- Follow the technical design in `docs/TECH_DOC.md`.
- Use Clean Architecture with feature-based separation.

## Architecture
- Layers: Presentation (BLoC), Domain (entities/use cases), Data (datasources/repositories).
- Use `flutter_bloc` for state management.
- Remote: TMDB API via `dio`.
- Local: SQLite via `sqflite`.

## API & Secrets
- TMDB base URL: `https://api.themoviedb.org/3`.
- Use the Discover endpoint for movies and genre list for mapping.
- API key must be loaded from `.env` via `flutter_dotenv`.
- Never commit `.env`; keep `.env.example` updated.

## Testing & TDD
- Use TDD: write tests first for new behavior.
- Prefer unit tests for use cases/repositories/BLoCs.
- Update widget tests when UI behavior changes.
- Run `flutter test` after meaningful changes.

## Git Workflow
- Commit changes incrementally (small, logical commits).
- Do not amend commits unless explicitly asked.

## UX Requirements
- Swipe discovery with no repeats.
- Saved list with swipe-to-delete confirmation.
- Saved list supports genre filtering and sorting.
- Discovery cards show rating, vote count, genres, and overview.

## Data Rules
- Persist interactions to prevent repeats.
- Store rating, vote count, genre IDs, and release date in SQLite.
- Use caching for genre list in repository.
