import 'package:equatable/equatable.dart';

/// Base class for all auth events.
abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Check if user is already authenticated on app start.
class CheckAuthRequested extends AuthEvent {
  const CheckAuthRequested();
}

/// User tapped the login button.
class LoginRequested extends AuthEvent {
  const LoginRequested();
}

/// Deep link received from TMDB after approval.
class DeepLinkReceived extends AuthEvent {
  const DeepLinkReceived({this.requestToken});

  /// The request token from the deep link, if available.
  final String? requestToken;

  @override
  List<Object?> get props => [requestToken];
}

/// Auth flow completed with a request token.
class AuthCompletionRequested extends AuthEvent {
  const AuthCompletionRequested(this.requestToken);

  final String requestToken;

  @override
  List<Object?> get props => [requestToken];
}

/// User denied the TMDB approval flow.
class AuthApprovalDenied extends AuthEvent {
  const AuthApprovalDenied();
}

/// User requested to log out.
class LogoutRequested extends AuthEvent {
  const LogoutRequested();
}
