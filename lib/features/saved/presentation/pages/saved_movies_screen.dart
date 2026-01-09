import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

import '../../../../core/config/tmdb_config.dart';
import '../../../discovery/domain/entities/genre.dart';
import '../../../discovery/domain/entities/movie.dart';
import '../../../discovery/domain/repositories/movie_repository.dart';
import '../../../discovery/domain/usecases/get_genres.dart';
import '../bloc/saved_movies_bloc.dart';
import '../bloc/saved_movies_event.dart';
import '../bloc/saved_movies_state.dart';

class SavedMoviesScreen extends StatelessWidget {
  const SavedMoviesScreen({super.key, required this.bloc});

  final SavedMoviesBloc bloc;

  @override
  Widget build(BuildContext context) {
    return _SavedMoviesView(bloc: bloc);
  }
}

enum SavedSortOption { custom, name, year, rating }

class _SavedMoviesView extends StatefulWidget {
  const _SavedMoviesView({required this.bloc});

  final SavedMoviesBloc bloc;

  @override
  State<_SavedMoviesView> createState() => _SavedMoviesViewState();
}

class _SavedMoviesViewState extends State<_SavedMoviesView> {
  final Map<int, String> _genreMap = {};
  bool _loadingGenres = false;
  bool _hasLoadedGenres = false;
  int? _selectedGenreId;
  SavedSortOption _sortOption = SavedSortOption.custom;
  bool _isSortAscending = true;

  @override
  Widget build(BuildContext context) {
    if (!_loadingGenres && !_hasLoadedGenres) {
      _loadGenres();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My PlotTwists')),
      body: SafeArea(
        child: BlocConsumer<SavedMoviesBloc, SavedMoviesState>(
          bloc: widget.bloc,
          listener: (context, state) {
            if (state is SavedMoviesNotice) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            if (state is SavedMoviesLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            final movies = _moviesFromState(state);
            if (movies != null) {
              final isCustomOrder = _sortOption == SavedSortOption.custom;
              _ensureSelectedGenreAvailable(_availableGenreIds(movies));
              final filtered = _applyFilters(movies);
              return RefreshIndicator(
                onRefresh: () async {
                  widget.bloc.add(const LoadSavedMoviesRequested());
                },
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: _FilterBar(
                        genres: _sortedGenres(movies),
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
                        onSortDirectionToggle: isCustomOrder
                            ? null
                            : () {
                                setState(() {
                                  _isSortAscending = !_isSortAscending;
                                });
                              },
                      ),
                    ),
                    if (filtered.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text(
                            'No saved movies match your filters.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      )
                    else if (isCustomOrder)
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        sliver: SliverReorderableList(
                          itemBuilder: (context, index) {
                            final movie = filtered[index];
                            return ReorderableDelayedDragStartListener(
                              key: ValueKey('saved-${movie.id}'),
                              index: index,
                              child: _buildMovieTile(movie),
                            );
                          },
                          itemCount: filtered.length,
                          onReorder: (oldIndex, newIndex) {
                            final reordered = _applyReorderToFullList(
                              fullList: movies,
                              filteredList: filtered,
                              oldIndex: oldIndex,
                              newIndex: newIndex,
                            );
                            widget.bloc.add(
                              ReorderSavedMoviesRequested(movies: reordered),
                            );
                          },
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            return _buildMovieTile(filtered[index]);
                          }, childCount: filtered.length),
                        ),
                      ),
                  ],
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: () async {
                widget.bloc.add(const LoadSavedMoviesRequested());
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  const SizedBox(height: 120),
                  Center(
                    child: Icon(
                      state is SavedMoviesError
                          ? Icons.error_outline
                          : Icons.bookmark_border,
                      size: 64,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    state is SavedMoviesError
                        ? 'Unable to load saved movies'
                        : 'No saved movies yet',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state is SavedMoviesError
                        ? state.message
                        : 'Swipe right on Discover to save movies for later.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: TextButton.icon(
                      onPressed: () =>
                          widget.bloc.add(const LoadSavedMoviesRequested()),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reload'),
                    ),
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
          content: Text('Delete "$title" from your saved list?'),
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

  Future<void> _loadGenres() async {
    _loadingGenres = true;
    try {
      final repository = Get.find<MovieRepository>();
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

  Widget _buildMovieTile(Movie movie) {
    final posterPath = movie.posterPath;
    final posterUrl = posterPath == null
        ? null
        : '${TmdbConfig.imageBaseUrl}$posterPath';
    final year = _yearForMovie(movie.releaseDate);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Dismissible(
        key: ValueKey('saved-dismiss-${movie.id}'),
        direction: DismissDirection.horizontal,
        confirmDismiss: (direction) {
          if (direction == DismissDirection.endToStart) {
            return _confirmDelete(context, movie.title);
          }
          return Future.value(true);
        },
        onDismissed: (direction) {
          if (direction == DismissDirection.startToEnd) {
            widget.bloc.add(MarkMovieAsWatchedRequested(movie: movie));
          } else if (direction == DismissDirection.endToStart) {
            widget.bloc.add(DeleteSavedMovieRequested(id: movie.id));
          }
        },
        background: const _SwipeBackground(
          color: Color(0xFF52C569),
          icon: Icons.visibility,
          alignment: Alignment.centerLeft,
          label: 'Watched',
        ),
        secondaryBackground: const _SwipeBackground(
          color: Color(0xFFE05656),
          icon: Icons.delete_outline,
          alignment: Alignment.centerRight,
          label: 'Delete',
        ),
        child: Material(
          color: const Color(0xFFF7F7F7),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            leading: posterUrl == null
                ? const Icon(Icons.local_movies)
                : ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CachedNetworkImage(
                      imageUrl: posterUrl,
                      width: 48,
                      fit: BoxFit.cover,
                    ),
                  ),
            title: Text(_titleWithYear(movie.title, year)),
            subtitle: Text(
              movie.overview.isEmpty ? 'Saved for later' : movie.overview,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  movie.voteAverage.toStringAsFixed(1),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Movie> _applyReorderToFullList({
    required List<Movie> fullList,
    required List<Movie> filteredList,
    required int oldIndex,
    required int newIndex,
  }) {
    final adjustedIndex = newIndex > oldIndex ? newIndex - 1 : newIndex;
    final reorderedFiltered = List<Movie>.from(filteredList);
    final moved = reorderedFiltered.removeAt(oldIndex);
    reorderedFiltered.insert(adjustedIndex, moved);

    final filteredIds = filteredList.map((movie) => movie.id).toSet();
    final updated = List<Movie>.from(fullList);
    var reorderedIndex = 0;
    for (var index = 0; index < updated.length; index += 1) {
      if (filteredIds.contains(updated[index].id)) {
        updated[index] = reorderedFiltered[reorderedIndex];
        reorderedIndex += 1;
      }
    }
    return updated;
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
    final genres = _availableGenreIds(
      movies,
    ).map((id) => Genre(id: id, name: _genreMap[id] ?? 'Genre $id')).toList();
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

    if (_sortOption == SavedSortOption.custom) {
      return filtered;
    }

    filtered.sort((a, b) {
      int compare;
      switch (_sortOption) {
        case SavedSortOption.custom:
          compare = 0;
          break;
        case SavedSortOption.name:
          compare = a.title.compareTo(b.title);
          break;
        case SavedSortOption.year:
          compare = _yearForMovie(
            a.releaseDate,
          ).compareTo(_yearForMovie(b.releaseDate));
          break;
        case SavedSortOption.rating:
          compare = a.voteAverage.compareTo(b.voteAverage);
          break;
      }
      return _isSortAscending ? compare : -compare;
    });

    return filtered;
  }

  List<Movie>? _moviesFromState(SavedMoviesState state) {
    if (state is SavedMoviesLoaded) {
      return state.movies;
    }
    if (state is SavedMoviesNotice) {
      return state.movies;
    }
    return null;
  }

  bool _defaultSortAscending(SavedSortOption option) {
    switch (option) {
      case SavedSortOption.custom:
        return true;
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

  String _titleWithYear(String title, int year) {
    if (year <= 0) {
      return title;
    }
    return '$title - $year';
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.color,
    required this.icon,
    required this.alignment,
    required this.label,
  });

  final Color color;
  final IconData icon;
  final Alignment alignment;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: alignment,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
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
  final VoidCallback? onSortDirectionToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<int?>(
              // ignore: deprecated_member_use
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
                  child: Text('All genres', overflow: TextOverflow.ellipsis),
                ),
                ...genres.map(
                  (genre) => DropdownMenuItem<int?>(
                    value: genre.id,
                    child: Text(genre.name, overflow: TextOverflow.ellipsis),
                  ),
                ),
              ],
              onChanged: onGenreChanged,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonFormField<SavedSortOption>(
              // ignore: deprecated_member_use
              value: sortOption,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Sort by',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: const [
                DropdownMenuItem(
                  value: SavedSortOption.custom,
                  child: Text('Custom order'),
                ),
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
            tooltip: onSortDirectionToggle == null
                ? 'Custom order'
                : isSortAscending
                ? 'Ascending'
                : 'Descending',
          ),
        ],
      ),
    );
  }
}
