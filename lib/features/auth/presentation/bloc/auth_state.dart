import 'package:equatable/equatable.dart';

/// Base class for all auth states.
abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Initial state before checking auth status.
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Loading state during auth operations.
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// User is authenticated and can access the app.
class Authenticated extends AuthState {
  const Authenticated({this.accountId});

  final int? accountId;

  @override
  List<Object?> get props => [accountId];
}

/// User is not authenticated, show login screen.
class Unauthenticated extends AuthState {
  const Unauthenticated();
}

/// Waiting for user to return from TMDB approval.
class AuthAwaitingApproval extends AuthState {
  const AuthAwaitingApproval(this.requestToken);

  final String requestToken;

  @override
  List<Object?> get props => [requestToken];
}

/// Error occurred during authentication.
class AuthError extends AuthState {
  const AuthError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
