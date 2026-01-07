import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/tmdb_config.dart';
import '../../../discovery/domain/entities/genre.dart';
import '../../../discovery/domain/entities/movie.dart';
import '../../../discovery/domain/repositories/movie_repository.dart';
import '../../../discovery/domain/usecases/get_genres.dart';
import '../bloc/saved_movies_bloc.dart';
import '../bloc/saved_movies_event.dart';
import '../bloc/saved_movies_state.dart';

class SavedMoviesScreen extends StatelessWidget {
  const SavedMoviesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _SavedMoviesView();
  }
}

enum SavedSortOption {
  name,
  year,
  rating,
}

class _SavedMoviesView extends StatefulWidget {
  const _SavedMoviesView();

  @override
  State<_SavedMoviesView> createState() => _SavedMoviesViewState();
}

class _SavedMoviesViewState extends State<_SavedMoviesView> {
  final Map<int, String> _genreMap = {};
  bool _loadingGenres = false;
  bool _hasLoadedGenres = false;
  int? _selectedGenreId;
  SavedSortOption _sortOption = SavedSortOption.name;
  bool _isSortAscending = true;

  @override
  Widget build(BuildContext context) {
    if (!_loadingGenres && !_hasLoadedGenres) {
      _loadGenres(context);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My PlotTwists'),
      ),
      body: SafeArea(
        child: BlocBuilder<SavedMoviesBloc, SavedMoviesState>(
          builder: (context, state) {
            if (state is SavedMoviesLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is SavedMoviesLoaded) {
              _ensureSelectedGenreAvailable(_availableGenreIds(state.movies));
              final movies = _applyFilters(state.movies);
              return RefreshIndicator(
                onRefresh: () async {
                  context
                      .read<SavedMoviesBloc>()
                      .add(const LoadSavedMoviesRequested());
                },
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: _FilterBar(
                        genres: _sortedGenres(state.movies),
                        selectedGenreId: _selectedGenreId,
                        sortOption: _sortOption,
                        isSortAscending: _isSortAscending,
                        onGenreChanged: (value) {
                          setState(() => _selectedGenreId = value);
                        },
                        onSortChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _sortOption = value;
                              _isSortAscending = _defaultSortAscending(value);
                            });
                          }
                        },
                        onSortDirectionToggle: () {
                          setState(() {
                            _isSortAscending = !_isSortAscending;
                          });
                        },
                      ),
                    ),
                    if (movies.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text(
                            'No saved movies match your filters.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final movie = movies[index];
                              final posterPath = movie.posterPath;
                              final posterUrl = posterPath == null
                                  ? null
                                  : '${TmdbConfig.imageBaseUrl}$posterPath';
                              final year = _yearForMovie(movie.releaseDate);

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Dismissible(
                                  key: ValueKey(movie.id),
                                  direction: DismissDirection.endToStart,
                                  confirmDismiss: (_) =>
                                      _confirmDelete(context, movie.title),
                                  onDismissed: (_) {
                                    context.read<SavedMoviesBloc>().add(
                                          DeleteSavedMovieRequested(
                                              id: movie.id),
                                        );
                                  },
                                  background: Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE05656),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 20),
                                    child: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.white,
                                    ),
                                  ),
                                  child: ListTile(
                                    tileColor: const Color(0xFFF7F7F7),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    leading: posterUrl == null
                                        ? const Icon(Icons.local_movies)
                                        : ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            child: CachedNetworkImage(
                                              imageUrl: posterUrl,
                                              width: 48,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                    title: Text(movie.title),
                                    subtitle: Text(
                                      movie.overview.isEmpty
                                          ? 'Saved for later'
                                          : movie.overview,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    trailing: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          movie.voteAverage.toStringAsFixed(1),
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelLarge,
                                        ),
                                        if (year > 0)
                                          Text(
                                            year.toString(),
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelSmall,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                            childCount: movies.length,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: () async {
                context
                    .read<SavedMoviesBloc>()
                    .add(const LoadSavedMoviesRequested());
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  const SizedBox(height: 120),
                  if (state is SavedMoviesError)
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                    )
                  else
                    const Text(
                      'No saved movies yet.',
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context, String title) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Remove saved movie?'),
          content: Text('Delete \"$title\" from your saved list?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  Future<void> _loadGenres(BuildContext context) async {
    _loadingGenres = true;
    try {
      final repository = context.read<MovieRepository>();
      final genres = await GetGenres(repository)();
      if (!mounted) {
        return;
      }
      setState(() {
        _genreMap
          ..clear()
          ..addEntries(genres.map((genre) => MapEntry(genre.id, genre.name)));
      });
    } catch (_) {
      return;
    } finally {
      _loadingGenres = false;
      _hasLoadedGenres = true;
    }
  }

  Set<int> _availableGenreIds(List<Movie> movies) {
    return movies.expand((movie) => movie.genreIds).toSet();
  }

  void _ensureSelectedGenreAvailable(Set<int> availableIds) {
    final selectedId = _selectedGenreId;
    if (selectedId != null && !availableIds.contains(selectedId)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        setState(() => _selectedGenreId = null);
      });
    }
  }

  List<Genre> _sortedGenres(List<Movie> movies) {
    final genres = _availableGenreIds(movies)
        .map((id) => Genre(id: id, name: _genreMap[id] ?? 'Genre $id'))
        .toList();
    genres.sort((a, b) => a.name.compareTo(b.name));
    return genres;
  }

  List<Movie> _applyFilters(List<Movie> movies) {
    final filtered = movies.where((movie) {
      if (_selectedGenreId == null) {
        return true;
      }
      return movie.genreIds.contains(_selectedGenreId);
    }).toList();

    filtered.sort((a, b) {
      int compare;
      switch (_sortOption) {
        case SavedSortOption.name:
          compare = a.title.compareTo(b.title);
          break;
        case SavedSortOption.year:
          compare =
              _yearForMovie(a.releaseDate).compareTo(_yearForMovie(b.releaseDate));
          break;
        case SavedSortOption.rating:
          compare = a.voteAverage.compareTo(b.voteAverage);
          break;
      }
      return _isSortAscending ? compare : -compare;
    });

    return filtered;
  }

  bool _defaultSortAscending(SavedSortOption option) {
    switch (option) {
      case SavedSortOption.name:
        return true;
      case SavedSortOption.year:
      case SavedSortOption.rating:
        return false;
    }
  }

  int _yearForMovie(String? releaseDate) {
    if (releaseDate == null || releaseDate.isEmpty) {
      return 0;
    }
    return int.tryParse(releaseDate.split('-').first) ?? 0;
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.genres,
    required this.selectedGenreId,
    required this.sortOption,
    required this.isSortAscending,
    required this.onGenreChanged,
    required this.onSortChanged,
    required this.onSortDirectionToggle,
  });

  final List<Genre> genres;
  final int? selectedGenreId;
  final SavedSortOption sortOption;
  final bool isSortAscending;
  final ValueChanged<int?> onGenreChanged;
  final ValueChanged<SavedSortOption?> onSortChanged;
  final VoidCallback onSortDirectionToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<int?>(
              value: selectedGenreId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Genre',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text(
                    'All genres',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ...genres.map(
                  (genre) => DropdownMenuItem<int?>(
                    value: genre.id,
                    child: Text(
                      genre.name,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
              onChanged: onGenreChanged,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonFormField<SavedSortOption>(
              value: sortOption,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Sort by',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: const [
                DropdownMenuItem(
                  value: SavedSortOption.name,
                  child: Text('Name'),
                ),
                DropdownMenuItem(
                  value: SavedSortOption.year,
                  child: Text('Year'),
                ),
                DropdownMenuItem(
                  value: SavedSortOption.rating,
                  child: Text('Rating'),
                ),
              ],
              onChanged: onSortChanged,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: onSortDirectionToggle,
            icon: Icon(
              isSortAscending ? Icons.arrow_upward : Icons.arrow_downward,
            ),
            tooltip: isSortAscending ? 'Ascending' : 'Descending',
          ),
        ],
      ),
    );
  }
}
