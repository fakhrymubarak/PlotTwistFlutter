import 'package:equatable/equatable.dart';

sealed class SavedMoviesEvent extends Equatable {
  const SavedMoviesEvent();

  @override
  List<Object?> get props => [];
}

final class LoadSavedMoviesRequested extends SavedMoviesEvent {
  const LoadSavedMoviesRequested();
}

final class DeleteSavedMovieRequested extends SavedMoviesEvent {
  const DeleteSavedMovieRequested({required this.id});

  final int id;

  @override
  List<Object?> get props => [id];
}
