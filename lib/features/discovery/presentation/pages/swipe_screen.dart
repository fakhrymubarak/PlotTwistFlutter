import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:shimmer/shimmer.dart';

import '../../domain/entities/movie.dart';
import '../../domain/repositories/movie_repository.dart';
import '../../domain/usecases/get_genres.dart';
import '../../domain/usecases/get_unseen_movies.dart';
import '../../domain/usecases/save_movie_interaction.dart';
import '../bloc/swipe_bloc.dart';
import '../bloc/swipe_event.dart';
import '../bloc/swipe_state.dart';
import '../widgets/movie_card.dart';

class SwipeScreen extends StatelessWidget {
  const SwipeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = context.read<MovieRepository>();
    return BlocProvider(
      create: (_) => SwipeBloc(
        getUnseenMovies: GetUnseenMovies(repository),
        saveMovieInteraction: SaveMovieInteraction(repository),
      )..add(const LoadMoviesRequested(page: 1)),
      child: const _SwipeView(),
    );
  }
}

class _SwipeView extends StatefulWidget {
  const _SwipeView();

  @override
  State<_SwipeView> createState() => _SwipeViewState();
}

class _SwipeViewState extends State<_SwipeView> {
  final CardSwiperController _controller = CardSwiperController();
  final Map<int, String> _genreMap = {};
  bool _loadingGenres = false;
  bool _hasLoadedGenres = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_loadingGenres && !_hasLoadedGenres) {
      _loadGenres(context);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('PlotTwist'),
      ),
      body: SafeArea(
        child: BlocBuilder<SwipeBloc, SwipeState>(
          builder: (context, state) {
            if (state is SwipeLoading) {
              return const Center(child: _SwipeLoadingPlaceholder());
            }
            if (state is SwipeError) {
              return _ErrorView(
                message: state.message,
                onRetry: () => context
                    .read<SwipeBloc>()
                    .add(const LoadMoviesRequested(page: 1)),
              );
            }
            if (state is SwipeEmpty) {
              return _EmptyView(
                onReload: () => context
                    .read<SwipeBloc>()
                    .add(const LoadMoviesRequested(page: 1)),
              );
            }
            if (state is SwipeLoaded) {
              if (state.movies.isEmpty) {
                return _EmptyView(
                  onReload: () => context
                      .read<SwipeBloc>()
                      .add(const LoadMoviesRequested(page: 1)),
                );
              }
              return Column(
                children: [
                  Expanded(
                    child: CardSwiper(
                      controller: _controller,
                      cardsCount: state.movies.length,
                      numberOfCardsDisplayed:
                          state.movies.length == 1 ? 1 : 2,
                      cardBuilder: (context, index, percentX, percentY) {
                        if (index >= state.movies.length) {
                          return const SizedBox.shrink();
                        }
                        final movie = state.movies[index];
                        return MovieCard(
                          movie: movie,
                          genres: _resolveGenres(movie.genreIds),
                        );
                      },
                      allowedSwipeDirection:
                          const AllowedSwipeDirection.symmetric(horizontal: true),
                      onSwipe: (previousIndex, currentIndex, direction) {
                        _handleSwipe(
                          state.movies,
                          previousIndex,
                          direction,
                        );
                        if (currentIndex != null &&
                            state.movies.length - currentIndex <= 2) {
                          context.read<SwipeBloc>().add(
                                LoadMoreRequested(page: state.nextPage),
                              );
                        }
                        return true;
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _SwipeActionButton(
                          icon: Icons.close,
                          color: const Color(0xFFE05656),
                          onPressed: () =>
                              _controller.swipe(CardSwiperDirection.left),
                        ),
                        const SizedBox(width: 24),
                        _SwipeActionButton(
                          icon: Icons.favorite,
                          color: const Color(0xFF52C569),
                          onPressed: () =>
                              _controller.swipe(CardSwiperDirection.right),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  void _handleSwipe(
    List<Movie> movies,
    int previousIndex,
    CardSwiperDirection direction,
  ) {
    if (previousIndex < 0 || previousIndex >= movies.length) {
      return;
    }
    final movie = movies[previousIndex];
    if (direction == CardSwiperDirection.right) {
      context.read<SwipeBloc>().add(SwipeRight(movie: movie));
    } else if (direction == CardSwiperDirection.left) {
      context.read<SwipeBloc>().add(SwipeLeft(movie: movie));
    }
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

  List<String> _resolveGenres(List<int> ids) {
    final names = <String>[];
    for (final id in ids) {
      final name = _genreMap[id];
      if (name != null && name.isNotEmpty) {
        names.add(name);
      }
    }
    return names;
  }
}

class _SwipeLoadingPlaceholder extends StatelessWidget {
  const _SwipeLoadingPlaceholder();

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: 0.9,
      heightFactor: 0.75,
      child: Shimmer.fromColors(
        baseColor: const Color(0xFFE0E0E0),
        highlightColor: const Color(0xFFF5F5F5),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
    );
  }
}

class _SwipeActionButton extends StatelessWidget {
  const _SwipeActionButton({
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: CircleAvatar(
        radius: 28,
        backgroundColor: color,
        child: IconButton(
          icon: Icon(icon, color: Colors.white),
          onPressed: onPressed,
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.onReload});

  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.movie_filter_outlined, size: 64),
          const SizedBox(height: 12),
          Text(
            'No more movies right now',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onReload,
            child: const Text('Reload'),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text(
              'Something went wrong',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: onRetry,
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
