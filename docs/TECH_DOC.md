# Technical Design Document: PlotTwist Mobile Application

**Version:** 1.0
**App Name:** PlotTwist  
**Date:** 2026-01-06  
**Status:** Draft  
**Platform:** Flutter (Android & iOS)

---

## 1. Executive Summary
PlotTwist is a Flutter mobile application that lets users discover movies through a Tinder-like swipe interface. Users swipe right to save (whitelist) movies to a local database and left to discard them. The application enforces a strict no-repeats policy so processed movies do not reappear in the discovery feed.

## 2. Architecture Overview
The application follows Clean Architecture principles combined with the BLoC (Business Logic Component) pattern for state management. This ensures separation of concerns, testability, and scalability.

### 2.1 Layer Breakdown
1. **Presentation Layer**: UI widgets (Swipe Cards) and BLoC modules.
2. **Domain Layer**: Pure Dart classes representing entities and use cases (business logic).
3. **Data Layer**: Repositories, API clients (Dio/Http), and local database (SQLite).

### 2.2 Technology Stack
- **Framework**: Flutter
- **Language**: Dart
- **State Management**: `flutter_bloc` (mandatory)
- **Network**: `dio` or `http`
- **Local Database**: `sqflite` (structured SQL storage)
- **UI Components**: `flutter_card_swiper` (swipe animation)

---

## 3. Data Layer Implementation

### 3.1 Remote Data Source (TMDB API)
While the generic requirements mention the Changes API, we will use the Discover endpoint to fetch the metadata (posters, titles) required for the card UI.

- **Base URL**: `https://api.themoviedb.org/3`
- **Primary Endpoint**: `GET /discover/movie`
- **Parameters**:
  - `api_key`: [KEY]
  - `sort_by`: `popularity.desc` (high relevance)
  - `page`: dynamic (controlled by pagination logic)

**Response Model (JSON snippet):**
```json
{
  "page": 1,
  "results": [
    {
      "id": 550,
      "title": "Fight Club",
      "poster_path": "/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg",
      "overview": "..."
    }
  ]
}
```

### 3.2 Local Data Source (SQLite)
To satisfy the requirement "saved movie should not shown again," PlotTwist must persist all interactions (both saves and discards).

- **Database**: `plottwist.db`
- **Table**: `movies`

| Column | Type | Description |
| --- | --- | --- |
| id | INTEGER PK | TMDB movie ID |
| title | TEXT | Movie title (offline viewing of whitelist) |
| poster_path | TEXT | Image URL suffix |
| status | TEXT | Enum: `SAVED` (right swipe) or `DISCARDED` (left swipe) |
| interacted_at | INTEGER | Timestamp |

---

## 4. Business Logic (No-Repeats Algorithm)
The core complexity lies in ensuring the feed only shows unseen movies. This logic lives in the repository implementation.

### 4.1 Filtering Logic Flow
1. **Request**: BLoC requests a batch of movies.
2. **Fetch Local IDs**: Repository queries SQLite: `SELECT id FROM movies`.
3. **Fetch Remote**: Repository calls `GET /discover/movie?page=X`.
4. **Filter**: Remove any movie whose ID is already in SQLite.
5. **Recursion (Edge Case)**: If the filtered list is empty, increment the page index and repeat until valid movies are found.

**Pseudo-code:**
```dart
final seenIds = await localDatabase.getAllIds();
final validMovies = remoteList
    .where((movie) => !seenIds.contains(movie.id))
    .toList();
```

---

## 5. BLoC State Management
We use a dedicated `SwipeBloc` to manage the card stack.

### 5.1 Events
- `LoadMoviesEvent`: Triggered on app start or when the stack is running low.
- `SwipeRightEvent(Movie movie)`: Triggered when the user likes a movie.
  - Action: Save to DB with status `SAVED`.
- `SwipeLeftEvent(Movie movie)`: Triggered when the user passes.
  - Action: Save to DB with status `DISCARDED`.

### 5.2 States
- `SwipeLoading`: Initial spinner.
- `SwipeLoaded`: Contains `List<Movie> movies` for rendering.
- `SwipeError`: Network failures or API limits.
- `SwipeEmpty`: No more movies available (end of content).

### 5.3 Code Structure (Snippet)
```dart
// swipe_bloc.dart
class SwipeBloc extends Bloc<SwipeEvent, SwipeState> {
  final PlotTwistRepository repository;

  SwipeBloc(this.repository) : super(SwipeLoading()) {
    on<LoadMoviesEvent>(_onLoadMovies);
    on<SwipeRightEvent>(_onSwipeRight);
    on<SwipeLeftEvent>(_onSwipeLeft);
  }

  Future<void> _onLoadMovies(event, emit) async {
    try {
      final movies = await repository.getUnseenMovies();
      emit(SwipeLoaded(movies: movies));
    } catch (e) {
      emit(SwipeError(e.toString()));
    }
  }

  Future<void> _onSwipeRight(SwipeRightEvent event, emit) async {
    // Fire-and-forget save to keep UI snappy.
    repository.saveMovie(event.movie, status: MovieStatus.saved);
  }
}
```

---

## 6. User Interface Design

### 6.1 Screens
**Main Discovery Screen**
- Component: CardSwiper (stack of widgets)
- Card content: Large poster image with title overlay at bottom
- Buttons: "X" (left) and "Heart" (right) floating buttons below the stack

**Whitelist Screen (My PlotTwists)**
- Simple ListView or GridView querying the local SQLite DB:
  - `SELECT * FROM movies WHERE status = 'SAVED'`

### 6.2 UX Flow
1. User opens PlotTwist.
2. `SwipeBloc` initializes and shows loading.
3. Cards appear.
4. User swipes right: card flies off, movie saved to DB (background).
5. User swipes left: card flies off, movie marked as seen in DB.
6. User restarts app: previously swiped movies are filtered out.

---

## 7. Implementation Plan

### Phase 1: Setup
- Initialize Flutter project `plot_twist`.
- Add dependencies: `flutter_bloc`, `equatable`, `dio`, `sqflite`, `path_provider`, `cached_network_image`.

### Phase 2: Data Layer
- Create `DatabaseHelper` (SQLite).
- Create `TmdbService` (Dio).
- Implement `PlotTwistRepository` with filtering logic.

### Phase 3: BLoC and UI
- Implement `SwipeBloc`.
- Build `MovieCard` widget.
- Integrate `SwipeScreen` with `BlocBuilder`.

### Phase 4: Whitelist
- Create `SavedMoviesScreen` to display database contents.
