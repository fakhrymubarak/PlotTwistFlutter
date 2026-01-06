import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/tmdb_config.dart';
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

class _SavedMoviesView extends StatelessWidget {
  const _SavedMoviesView();

  @override
  Widget build(BuildContext context) {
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
              return RefreshIndicator(
                onRefresh: () async {
                  context
                      .read<SavedMoviesBloc>()
                      .add(const LoadSavedMoviesRequested());
                },
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.movies.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final movie = state.movies[index];
                    final posterPath = movie.posterPath;
                    final posterUrl = posterPath == null
                        ? null
                        : '${TmdbConfig.imageBaseUrl}$posterPath';

                    return ListTile(
                      tileColor: const Color(0xFFF7F7F7),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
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
                      title: Text(movie.title),
                      subtitle: Text(
                        movie.overview.isEmpty
                            ? 'Saved for later'
                            : movie.overview,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  },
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
}
