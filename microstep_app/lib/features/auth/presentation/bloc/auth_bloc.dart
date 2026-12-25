import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../profile/domain/usecases/profile_usecases.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth_usecases.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required AuthRepository repository,
    required LoginUseCase loginUseCase,
    required RegisterUseCase registerUseCase,
    required GuestLoginUseCase guestLoginUseCase,
    required GetCurrentUserUseCase getCurrentUserUseCase,
    required BindEmailUseCase bindEmailUseCase,
    required ForgotPasswordUseCase forgotPasswordUseCase,
    required ResetPasswordUseCase resetPasswordUseCase,
    required LogoutUseCase logoutUseCase,
    UpdateProfileUseCase? updateProfileUseCase,
    ChangePasswordUseCase? changePasswordUseCase,
  })  : _repository = repository,
        _login = loginUseCase,
        _register = registerUseCase,
        _guestLogin = guestLoginUseCase,
        _getCurrentUser = getCurrentUserUseCase,
        _bindEmail = bindEmailUseCase,
        _forgotPassword = forgotPasswordUseCase,
        _resetPassword = resetPasswordUseCase,
        _logout = logoutUseCase,
        _updateProfile = updateProfileUseCase,
        _changePassword =
            changePasswordUseCase ?? ChangePasswordUseCase(repository),
        super(const AuthState()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthLoginSubmitted>(_onLoginSubmitted);
    on<AuthRegisterSubmitted>(_onRegisterSubmitted);
    on<AuthGuestLoginRequested>(_onGuestLoginRequested);
    on<AuthBindEmailSubmitted>(_onBindEmailSubmitted);
    on<AuthForgotPasswordSubmitted>(_onForgotPasswordSubmitted);
    on<AuthResetPasswordSubmitted>(_onResetPasswordSubmitted);
    on<AuthAccountUpdateSubmitted>(_onAccountUpdateSubmitted);
    on<AuthChangePasswordSubmitted>(_onChangePasswordSubmitted);
    on<AuthUserSnapshotUpdated>(_onUserSnapshotUpdated);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthSessionExpiredDetected>(_onSessionExpired);
    on<AuthErrorCleared>(_onErrorCleared);

    _sessionSubscription = _repository.onSessionExpired.listen((_) {
      add(const AuthSessionExpiredDetected());
    });
  }

  final AuthRepository _repository;
  final LoginUseCase _login;
  final RegisterUseCase _register;
  final GuestLoginUseCase _guestLogin;
  final GetCurrentUserUseCase _getCurrentUser;
  final BindEmailUseCase _bindEmail;
  final ForgotPasswordUseCase _forgotPassword;
  final ResetPasswordUseCase _resetPassword;
  final LogoutUseCase _logout;
  final UpdateProfileUseCase? _updateProfile;
  final ChangePasswordUseCase _changePassword;
  StreamSubscription<void>? _sessionSubscription;

  Future<void> _onCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));
    final hasTokens = await _repository.hasSavedTokens();
    if (!hasTokens) {
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          clearUser: true,
        ),
      );
      return;
    }

    final result = await _getCurrentUser(const NoParams());
    result.fold(
      onFailure: (failure) {
        if (failure is AuthFailure) {
          emit(
            state.copyWith(
              status: AuthStatus.unauthenticated,
              clearUser: true,
            ),
          );
        } else {
          // Offline with valid stored tokens: expose error with retry without wiping tokens.
          emit(
            state.copyWith(
              status: AuthStatus.error,
              errorMessage: failure.message,
            ),
          );
        }
      },
      onSuccess: (user) => emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onLoginSubmitted(
    AuthLoginSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      state.copyWith(
        status: AuthStatus.loading,
        clearError: true,
        clearInfo: true,
      ),
    );
    final result = await _login(
      LoginParams(username: event.username, password: event.password),
    );
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          status: AuthStatus.error,
          errorMessage: failure.message,
        ),
      ),
      onSuccess: (session) => emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: session.user,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onRegisterSubmitted(
    AuthRegisterSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      state.copyWith(
        status: AuthStatus.loading,
        clearError: true,
        clearInfo: true,
      ),
    );
    final result = await _register(
      RegisterParams(
        username: event.username,
        password: event.password,
        displayName: event.displayName,
        email: event.email,
      ),
    );
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          status: AuthStatus.error,
          errorMessage: failure.message,
        ),
      ),
      onSuccess: (session) => emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: session.user,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onGuestLoginRequested(
    AuthGuestLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      state.copyWith(
        status: AuthStatus.loading,
        clearError: true,
        clearInfo: true,
      ),
    );
    final result = await _guestLogin(const NoParams());
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          status: AuthStatus.error,
          errorMessage: failure.message,
        ),
      ),
      onSuccess: (session) => emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: session.user,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onBindEmailSubmitted(
    AuthBindEmailSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      state.copyWith(
        isActionInProgress: true,
        clearError: true,
        clearInfo: true,
      ),
    );
    final result = await _bindEmail(
      BindEmailParams(
        email: event.email,
        username: event.username,
        password: event.password,
        displayName: event.displayName,
      ),
    );
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          isActionInProgress: false,
          errorMessage: failure.message,
        ),
      ),
      onSuccess: (updatedUser) => emit(
        state.copyWith(
          isActionInProgress: false,
          user: updatedUser,
          infoMessage: 'Почта успешно привязана.',
          infoCode: 'email_bound',
          actionCounter: state.actionCounter + 1,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onForgotPasswordSubmitted(
    AuthForgotPasswordSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      state.copyWith(
        isActionInProgress: true,
        clearError: true,
        clearInfo: true,
      ),
    );
    final result = await _forgotPassword(event.email);
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          isActionInProgress: false,
          errorMessage: failure.message,
        ),
      ),
      onSuccess: (dispatch) => emit(
        state.copyWith(
          isActionInProgress: false,
          infoMessage: dispatch.message,
          debugResetToken: dispatch.debugResetToken,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onResetPasswordSubmitted(
    AuthResetPasswordSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      state.copyWith(
        isActionInProgress: true,
        clearError: true,
        clearInfo: true,
      ),
    );
    final result = await _resetPassword(
      ResetPasswordParams(
        resetToken: event.resetToken,
        newPassword: event.newPassword,
      ),
    );
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          isActionInProgress: false,
          errorMessage: failure.message,
        ),
      ),
      onSuccess: (message) => emit(
        state.copyWith(
          isActionInProgress: false,
          infoMessage: message,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onAccountUpdateSubmitted(
    AuthAccountUpdateSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    final updateProfile = _updateProfile;
    if (updateProfile == null) return;

    emit(
      state.copyWith(
        isActionInProgress: true,
        clearError: true,
        clearInfo: true,
      ),
    );
    final result = await updateProfile(
      UpdateProfileParams(
        displayName: event.displayName,
        username: event.username,
        email: event.email,
        clearEmail: event.clearEmail,
        bio: event.bio,
        avatarUrl: event.avatarUrl,
        clearAvatar: event.clearAvatar,
      ),
    );
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          isActionInProgress: false,
          errorMessage: failure.message,
          actionCounter: state.actionCounter + 1,
        ),
      ),
      onSuccess: (updatedUser) => emit(
        state.copyWith(
          isActionInProgress: false,
          user: updatedUser,
          infoCode: 'account_updated',
          infoMessage: 'account_updated',
          actionCounter: state.actionCounter + 1,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onChangePasswordSubmitted(
    AuthChangePasswordSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      state.copyWith(
        isActionInProgress: true,
        clearError: true,
        clearInfo: true,
      ),
    );
    final result = await _changePassword(
      ChangePasswordParams(
        currentPassword: event.currentPassword,
        newPassword: event.newPassword,
      ),
    );
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          isActionInProgress: false,
          errorMessage: failure.message,
          actionCounter: state.actionCounter + 1,
        ),
      ),
      onSuccess: (message) => emit(
        state.copyWith(
          isActionInProgress: false,
          infoCode: 'password_changed',
          infoMessage: message,
          actionCounter: state.actionCounter + 1,
          clearError: true,
        ),
      ),
    );
  }

  void _onUserSnapshotUpdated(
    AuthUserSnapshotUpdated event,
    Emitter<AuthState> emit,
  ) {
    if (event.user != null) {
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: event.user,
        ),
      );
      return;
    }
    final current = state.user;
    if (current == null) return;
    emit(
      state.copyWith(
        user: current.copyWith(
          xpTotal: event.xpTotal,
          coinsBalance: event.coinsBalance,
          currentStreak: event.currentStreak,
        ),
      ),
    );
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _logout(const NoParams());
    emit(
      const AuthState(
        status: AuthStatus.unauthenticated,
      ),
    );
  }

  void _onSessionExpired(
    AuthSessionExpiredDetected event,
    Emitter<AuthState> emit,
  ) {
    emit(
      const AuthState(
        status: AuthStatus.unauthenticated,
        errorMessage: 'Сессия истекла. Войдите снова.',
      ),
    );
  }

  void _onErrorCleared(
    AuthErrorCleared event,
    Emitter<AuthState> emit,
  ) {
    emit(
      state.copyWith(
        clearError: true,
        clearInfo: true,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _sessionSubscription?.cancel();
    return super.close();
  }
}
