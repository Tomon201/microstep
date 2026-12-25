import '../../../../core/errors/failures.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/hive_cache_storage.dart';
import '../../../../core/storage/preferences_storage.dart';
import '../../../../core/storage/secure_token_storage.dart';
import '../../domain/entities/auth_session_entity.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

final class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required TokenStorage tokenStorage,
    required PreferencesStorage preferencesStorage,
    required HiveCacheStorage hiveCacheStorage,
    required DioClient dioClient,
  })  : _remote = remoteDataSource,
        _tokenStorage = tokenStorage,
        _preferences = preferencesStorage,
        _hiveCache = hiveCacheStorage,
        _dioClient = dioClient;

  final AuthRemoteDataSource _remote;
  final TokenStorage _tokenStorage;
  final PreferencesStorage _preferences;
  final HiveCacheStorage _hiveCache;
  final DioClient _dioClient;

  @override
  Stream<void> get onSessionExpired => _dioClient.onSessionExpired;

  @override
  Future<bool> hasSavedTokens() => _tokenStorage.hasTokens();

  Future<void> _persistSession(AuthSessionEntity session) async {
    await _tokenStorage.saveTokens(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
    );
    await _syncUserPrefs(session.user);
  }

  Future<void> _syncUserPrefs(UserEntity user) async {
    await _preferences.setLocaleCode(user.preferredLang);
    await _preferences.setReminderEnabled(user.reminderEnabled);
    await _preferences.setReminderTime(user.reminderTime);
  }

  @override
  Future<Result<AuthSessionEntity>> register({
    required String username,
    required String password,
    String? displayName,
    String? email,
  }) async {
    try {
      final session = await _remote.register(
        username: username,
        password: password,
        displayName: displayName,
        email: email,
      );
      await _persistSession(session);
      return Success(session);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<AuthSessionEntity>> login({
    required String username,
    required String password,
  }) async {
    try {
      final session = await _remote.login(
        username: username,
        password: password,
      );
      await _persistSession(session);
      return Success(session);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<AuthSessionEntity>> loginAsGuest() async {
    try {
      final session = await _remote.loginAsGuest();
      await _persistSession(session);
      return Success(session);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<UserEntity>> getCurrentUser() async {
    try {
      final user = await _remote.getMe();
      await _syncUserPrefs(user);
      return Success(user);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<UserEntity>> bindEmail({
    required String email,
    String? username,
    String? password,
    String? displayName,
  }) async {
    try {
      final user = await _remote.bindEmail(
        email: email,
        username: username,
        password: password,
        displayName: displayName,
      );
      return Success(user);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<PasswordResetDispatchEntity>> forgotPassword(
    String email,
  ) async {
    try {
      final res = await _remote.forgotPassword(email);
      return Success(res);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<String>> resetPassword({
    required String resetToken,
    required String newPassword,
  }) async {
    try {
      final message = await _remote.resetPassword(
        resetToken: resetToken,
        newPassword: newPassword,
      );
      return Success(message);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<String>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final message = await _remote.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return Success(message);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await _tokenStorage.clearTokens();
      await _preferences.setLastContinueItemJson(null);
      await _hiveCache.clearAllUserCaches();
      return const Success(null);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }
}
