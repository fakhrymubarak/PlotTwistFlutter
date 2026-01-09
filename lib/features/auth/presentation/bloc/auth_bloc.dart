import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/exceptions/auth_exceptions.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

/// Bloc for managing authentication state.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required AuthRepository authRepository})
    : _authRepository = authRepository,
      super(const AuthInitial()) {
    on<CheckAuthRequested>(_onCheckAuthRequested);
    on<LoginRequested>(_onLoginRequested);
    on<DeepLinkReceived>(_onDeepLinkReceived);
    on<AuthCompletionRequested>(_onAuthCompletionRequested);
    on<AuthApprovalDenied>(_onAuthApprovalDenied);
    on<LogoutRequested>(_onLogoutRequested);
  }

  final AuthRepository _authRepository;

  Future<void> _onCheckAuthRequested(
    CheckAuthRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final isLoggedIn = await _authRepository.isLoggedIn();
      if (isLoggedIn) {
        final accountId = await _authRepository.getAccountId();
        if (accountId == null) {
          await _authRepository.logout();
          emit(const Unauthenticated());
          return;
        }
        emit(Authenticated(accountId: accountId));
      } else {
        emit(const Unauthenticated());
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final requestToken = await _authRepository.startAuth();
      emit(AuthAwaitingApproval(requestToken));
    } catch (e) {
      emit(AuthError('Failed to start login: ${e.toString()}'));
    }
  }

  Future<void> _onDeepLinkReceived(
    DeepLinkReceived event,
    Emitter<AuthState> emit,
  ) async {
    if (event.requestToken != null && event.requestToken!.isNotEmpty) {
      add(AuthCompletionRequested(event.requestToken!));
      return;
    }

    // If we're waiting for approval, complete the auth
    final currentState = state;
    if (currentState is AuthAwaitingApproval) {
      add(AuthCompletionRequested(currentState.requestToken));
    } else {
      // Try to get pending request token
      final pendingToken = await _authRepository.getPendingRequestToken();
      if (pendingToken != null) {
        add(AuthCompletionRequested(pendingToken));
      }
    }
  }

  Future<void> _onAuthCompletionRequested(
    AuthCompletionRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _authRepository.completeAuth(event.requestToken);
      final accountId = await _authRepository.getAccountId();
      if (accountId == null) {
        await _authRepository.logout();
        emit(const AuthError('Failed to load account details.'));
        return;
      }
      emit(Authenticated(accountId: accountId));
    } on AuthDeniedException catch (e) {
      await _authRepository.clearPendingRequestToken();
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError('Failed to complete login: ${e.toString()}'));
    }
  }

  Future<void> _onAuthApprovalDenied(
    AuthApprovalDenied event,
    Emitter<AuthState> emit,
  ) async {
    await _authRepository.clearPendingRequestToken();
    emit(const AuthError('Login was cancelled.'));
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _authRepository.logout();
      emit(const Unauthenticated());
    } catch (e) {
      emit(AuthError('Failed to logout: ${e.toString()}'));
    }
  }
}
