import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../features/discovery/presentation/pages/swipe_screen.dart';
import '../features/discovery/domain/repositories/movie_repository.dart';
import '../features/discovery/domain/usecases/delete_saved_movie.dart';
import '../features/discovery/domain/usecases/get_saved_movies.dart';
import '../features/saved/presentation/pages/saved_movies_screen.dart';
import '../features/saved/presentation/bloc/saved_movies_bloc.dart';
import '../features/saved/presentation/bloc/saved_movies_event.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  late final SavedMoviesBloc _savedMoviesBloc;

  final List<Widget> _screens = const [
    SwipeScreen(),
    SavedMoviesScreen(),
  ];

  @override
  void initState() {
    super.initState();
    final repository = context.read<MovieRepository>();
    _savedMoviesBloc = SavedMoviesBloc(
      getSavedMovies: GetSavedMovies(repository),
      deleteSavedMovie: DeleteSavedMovie(repository),
    )..add(const LoadSavedMoviesRequested());
  }

  @override
  void dispose() {
    _savedMoviesBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _savedMoviesBloc,
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: _screens,
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _index,
          onTap: _onTabSelected,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.swipe),
              label: 'Discover',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bookmark),
              label: 'Saved',
            ),
          ],
        ),
      ),
    );
  }

  void _onTabSelected(int value) {
    setState(() => _index = value);
    if (value == 1) {
      _savedMoviesBloc.add(const LoadSavedMoviesRequested());
    }
  }
}
