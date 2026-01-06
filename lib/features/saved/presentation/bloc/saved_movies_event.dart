import 'package:equatable/equatable.dart';

sealed class SavedMoviesEvent extends Equatable {
  const SavedMoviesEvent();

  @override
  List<Object?> get props => [];
}

final class LoadSavedMoviesRequested extends SavedMoviesEvent {
  const LoadSavedMoviesRequested();
}
