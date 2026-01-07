import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/network/network_inspector.dart';
import '../features/discovery/domain/repositories/movie_repository.dart';
import 'home_shell.dart';

class PlotTwistApp extends StatelessWidget {
  const PlotTwistApp({
    super.key,
    required this.repository,
    required this.networkInspector,
  });

  final MovieRepository repository;
  final NetworkInspector networkInspector;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: repository),
        RepositoryProvider.value(value: networkInspector),
      ],
      child: MaterialApp(
        title: 'PlotTwist',
        navigatorKey: networkInspector.navigatorKey,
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
