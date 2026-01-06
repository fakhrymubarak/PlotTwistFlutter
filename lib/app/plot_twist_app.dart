import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../features/discovery/domain/repositories/movie_repository.dart';
import 'home_shell.dart';

class PlotTwistApp extends StatelessWidget {
  const PlotTwistApp({super.key, required this.repository});

  final MovieRepository repository;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: repository,
      child: MaterialApp(
        title: 'PlotTwist',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1B3A57),
          ),
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF2F2F2),
        ),
        home: const HomeShell(),
      ),
    );
  }
}
