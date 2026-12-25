import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/ai_generation/data/datasources/ai_remote_data_source.dart';
import '../../features/ai_generation/data/repositories/ai_repository_impl.dart';
import '../../features/ai_generation/domain/repositories/ai_repository.dart';
import '../../features/ai_generation/domain/usecases/ai_course_usecases.dart';
import '../../features/ai_generation/presentation/bloc/ai_course_bloc.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/auth_usecases.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/battles/data/datasources/battle_ws_data_source.dart';
import '../../features/battles/data/datasources/battles_remote_data_source.dart';
import '../../features/battles/data/repositories/battles_repository_impl.dart';
import '../../features/battles/domain/repositories/battles_repository.dart';
import '../../features/battles/domain/usecases/battles_usecases.dart';
import '../../features/battles/presentation/bloc/battle_room/battle_room_bloc.dart';
import '../../features/battles/presentation/bloc/battlefield_detail/battlefield_detail_bloc.dart';
import '../../features/battles/presentation/bloc/battlefield_editor/battlefield_editor_bloc.dart';
import '../../features/battles/presentation/bloc/battles_hub/battles_hub_bloc.dart';
import '../../features/courses/data/datasources/courses_local_data_source.dart';
import '../../features/courses/data/datasources/courses_remote_data_source.dart';
import '../../features/courses/data/repositories/courses_repository_impl.dart';
import '../../features/courses/domain/repositories/courses_repository.dart';
import '../../features/courses/domain/usecases/courses_usecases.dart';
import '../../features/courses/domain/usecases/course_builder_usecases.dart';
import '../../features/courses/presentation/bloc/course_detail/course_detail_bloc.dart';
import '../../features/courses/presentation/bloc/course_editor/course_editor_bloc.dart';
import '../../features/courses/presentation/bloc/courses_feed/courses_feed_bloc.dart';
import '../../features/courses/presentation/bloc/lesson_player/lesson_player_bloc.dart';
import '../../features/mistakes/data/datasources/mistakes_remote_data_source.dart';
import '../../features/mistakes/data/repositories/mistakes_repository_impl.dart';
import '../../features/mistakes/domain/repositories/mistakes_repository.dart';
import '../../features/mistakes/domain/usecases/mistakes_usecases.dart';
import '../../features/mistakes/presentation/bloc/mistakes_workout_bloc.dart';
import '../../features/profile/data/datasources/profile_remote_data_source.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/domain/usecases/profile_usecases.dart';
import '../../features/profile/presentation/bloc/profile/profile_bloc.dart';
import '../../features/profile/presentation/bloc/wallet/wallet_bloc.dart';
import '../../features/quizlet/data/datasources/quizlet_local_data_source.dart';
import '../../features/quizlet/data/datasources/quizlet_remote_data_source.dart';
import '../../features/quizlet/data/repositories/quizlet_repository_impl.dart';
import '../../features/quizlet/domain/repositories/quizlet_repository.dart';
import '../../features/quizlet/domain/usecases/quizlet_usecases.dart';
import '../../features/quizlet/presentation/bloc/folders/folders_bloc.dart';
import '../../features/quizlet/presentation/bloc/module_detail/module_detail_bloc.dart';
import '../../features/quizlet/presentation/bloc/module_editor/module_editor_bloc.dart';
import '../../features/quizlet/presentation/bloc/quizlet_study/quizlet_study_bloc.dart';
import '../../features/quizlet/presentation/bloc/smart_import/smart_import_bloc.dart';
import '../../features/settings/data/datasources/settings_remote_data_source.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/domain/usecases/settings_usecases.dart';
import '../../features/settings/presentation/bloc/settings_bloc.dart';
import '../../features/sync_and_media/data/datasources/sync_media_remote_data_source.dart';
import '../../features/sync_and_media/data/repositories/sync_media_repository_impl.dart';
import '../../features/sync_and_media/domain/repositories/sync_media_repository.dart';
import '../../features/sync_and_media/domain/usecases/sync_media_usecases.dart';
import '../../features/sync_and_media/presentation/bloc/offline_sync_bloc.dart';
import '../media/device_media_picker.dart';
import '../navigation/navigation_cubit.dart';
import '../network/dio_client.dart';
import '../storage/hive_cache_storage.dart';
import '../storage/preferences_storage.dart';
import '../storage/secure_token_storage.dart';

final GetIt sl = GetIt.instance;

/// Initializes all Clean Architecture layers (Core Storage & Network ->
/// DataSources -> Repositories -> UseCases -> BLoCs/Cubits).
Future<void> initDependencies() async {
  if (sl.isRegistered<DioClient>()) return;

  // --- 1. Core Storage & Network ---
  final sharedPrefs = await SharedPreferences.getInstance();
  final hiveCache = await HiveCacheStorage.init();

  sl
    ..registerLazySingleton<TokenStorage>(SecureTokenStorage.new)
    ..registerLazySingleton<PreferencesStorage>(
      () => PreferencesStorage(sharedPrefs),
    )
    ..registerLazySingleton<HiveCacheStorage>(() => hiveCache)
    ..registerLazySingleton<DeviceMediaPicker>(DeviceMediaPicker.new)
    ..registerLazySingleton<DioClient>(
      () => DioClient(tokenStorage: sl<TokenStorage>()),
    );

  // --- 2. DataSources (Remote + Local) ---
  sl
    ..registerLazySingleton<SettingsRemoteDataSource>(
      () => SettingsRemoteDataSourceImpl(sl<DioClient>()),
    )
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(sl<DioClient>()),
    )
    ..registerLazySingleton<CoursesRemoteDataSource>(
      () => CoursesRemoteDataSourceImpl(sl<DioClient>()),
    )
    ..registerLazySingleton<CoursesLocalDataSource>(
      () => CoursesLocalDataSource(
        hiveCache: sl<HiveCacheStorage>(),
        preferences: sl<PreferencesStorage>(),
      ),
    )
    ..registerLazySingleton<AiRemoteDataSource>(
      () => AiRemoteDataSourceImpl(sl<DioClient>()),
    )
    ..registerLazySingleton<QuizletRemoteDataSource>(
      () => QuizletRemoteDataSourceImpl(sl<DioClient>()),
    )
    ..registerLazySingleton<QuizletLocalDataSource>(
      () => QuizletLocalDataSource(
        hiveCache: sl<HiveCacheStorage>(),
        preferences: sl<PreferencesStorage>(),
      ),
    )
    ..registerLazySingleton<MistakesRemoteDataSource>(
      () => MistakesRemoteDataSourceImpl(sl<DioClient>()),
    )
    ..registerLazySingleton<ProfileRemoteDataSource>(
      () => ProfileRemoteDataSourceImpl(sl<DioClient>()),
    )
    ..registerLazySingleton<SyncMediaRemoteDataSource>(
      () => SyncMediaRemoteDataSourceImpl(sl<DioClient>()),
    )
    ..registerLazySingleton<BattlesRemoteDataSource>(
      () => BattlesRemoteDataSourceImpl(sl<DioClient>()),
    )
    ..registerLazySingleton<BattleWsDataSource>(
      () => BattleWsDataSourceImpl(tokenStorage: sl<TokenStorage>()),
    );

  // --- 3. Repositories ---
  sl
    ..registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(
        preferencesStorage: sl<PreferencesStorage>(),
        tokenStorage: sl<TokenStorage>(),
        remoteDataSource: sl<SettingsRemoteDataSource>(),
      ),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        remoteDataSource: sl<AuthRemoteDataSource>(),
        tokenStorage: sl<TokenStorage>(),
        preferencesStorage: sl<PreferencesStorage>(),
        hiveCacheStorage: sl<HiveCacheStorage>(),
        dioClient: sl<DioClient>(),
      ),
    )
    ..registerLazySingleton<CoursesRepository>(
      () => CoursesRepositoryImpl(
        remoteDataSource: sl<CoursesRemoteDataSource>(),
        localDataSource: sl<CoursesLocalDataSource>(),
      ),
    )
    ..registerLazySingleton<AiRepository>(
      () => AiRepositoryImpl(sl<AiRemoteDataSource>()),
    )
    ..registerLazySingleton<QuizletRepository>(
      () => QuizletRepositoryImpl(
        remoteDataSource: sl<QuizletRemoteDataSource>(),
        localDataSource: sl<QuizletLocalDataSource>(),
      ),
    )
    ..registerLazySingleton<MistakesRepository>(
      () => MistakesRepositoryImpl(
        remoteDataSource: sl<MistakesRemoteDataSource>(),
        hiveCache: sl<HiveCacheStorage>(),
      ),
    )
    ..registerLazySingleton<ProfileRepository>(
      () => ProfileRepositoryImpl(sl<ProfileRemoteDataSource>()),
    )
    ..registerLazySingleton<SyncMediaRepository>(
      () => SyncMediaRepositoryImpl(
        remoteDataSource: sl<SyncMediaRemoteDataSource>(),
        hiveCache: sl<HiveCacheStorage>(),
        tokenStorage: sl<TokenStorage>(),
      ),
    )
    ..registerLazySingleton<BattlesRepository>(
      () => BattlesRepositoryImpl(
        remoteDataSource: sl<BattlesRemoteDataSource>(),
        wsDataSource: sl<BattleWsDataSource>(),
      ),
    );

  // --- 4. Domain UseCases ---
  sl
    // Settings
    ..registerLazySingleton(() => UpdateThemeModeUseCase(sl()))
    ..registerLazySingleton(() => UpdateLocaleUseCase(sl()))
    ..registerLazySingleton(() => UpdateReminderSettingsUseCase(sl()))
    // Auth
    ..registerLazySingleton(() => LoginUseCase(sl()))
    ..registerLazySingleton(() => RegisterUseCase(sl()))
    ..registerLazySingleton(() => GuestLoginUseCase(sl()))
    ..registerLazySingleton(() => GetCurrentUserUseCase(sl()))
    ..registerLazySingleton(() => BindEmailUseCase(sl()))
    ..registerLazySingleton(() => ForgotPasswordUseCase(sl()))
    ..registerLazySingleton(() => ResetPasswordUseCase(sl()))
    ..registerLazySingleton(() => ChangePasswordUseCase(sl()))
    ..registerLazySingleton(() => LogoutUseCase(sl()))
    // Courses & Reviews
    ..registerLazySingleton(() => GetCoursesFeedUseCase(sl()))
    ..registerLazySingleton(() => ToggleCourseBookmarkUseCase(sl()))
    ..registerLazySingleton(() => GetCourseDetailUseCase(sl()))
    ..registerLazySingleton(() => EnrollCourseUseCase(sl()))
    ..registerLazySingleton(() => DownloadCourseOfflineBundleUseCase(sl()))
    ..registerLazySingleton(() => CreateCourseUseCase(sl()))
    ..registerLazySingleton(() => CompleteLessonUseCase(sl()))
    ..registerLazySingleton(() => SaveLessonTermsToModuleUseCase(sl()))
    ..registerLazySingleton(() => GetCourseReviewsUseCase(sl()))
    // AI Course Generation
    ..registerLazySingleton(() => GetAiConfigUseCase(sl()))
    ..registerLazySingleton(() => GenerateAiCourseUseCase(sl()))
    // Quizlet
    ..registerLazySingleton(() => GetFoldersUseCase(sl()))
    ..registerLazySingleton(() => GetFolderDetailUseCase(sl()))
    ..registerLazySingleton(() => CreateFolderUseCase(sl()))
    ..registerLazySingleton(() => UpdateFolderUseCase(sl()))
    ..registerLazySingleton(() => DeleteFolderUseCase(sl()))
    ..registerLazySingleton(() => ToggleSaveFolderUseCase(sl()))
    ..registerLazySingleton(() => GetModulesUseCase(sl()))
    ..registerLazySingleton(() => GetModuleDetailUseCase(sl()))
    ..registerLazySingleton(() => CreateModuleUseCase(sl()))
    ..registerLazySingleton(() => UpdateModuleUseCase(sl()))
    ..registerLazySingleton(() => DeleteModuleUseCase(sl()))
    ..registerLazySingleton(() => AddTermUseCase(sl()))
    ..registerLazySingleton(() => UpdateTermUseCase(sl()))
    ..registerLazySingleton(() => DeleteTermUseCase(sl()))
    ..registerLazySingleton(() => ToggleFavoriteTermUseCase(sl()))
    ..registerLazySingleton(() => UpdateTermStatusUseCase(sl()))
    ..registerLazySingleton(() => PreviewSmartImportTextUseCase(sl()))
    ..registerLazySingleton(() => PreviewSmartImportFileUseCase(sl()))
    ..registerLazySingleton(() => CreateModuleViaSmartImportTextUseCase(sl()))
    ..registerLazySingleton(() => CreateModuleViaSmartImportFileUseCase(sl()))
    ..registerLazySingleton(() => CommitSmartImportTextUseCase(sl()))
    ..registerLazySingleton(() => CommitSmartImportFileUseCase(sl()))
    ..registerLazySingleton(() => SubmitQuizletSessionUseCase(sl()))
    // Mistakes Workout
    ..registerLazySingleton(() => GetMistakesQueueUseCase(sl()))
    ..registerLazySingleton(() => CompleteMistakesSessionUseCase(sl()))
    // Profile & Wallet
    ..registerLazySingleton(() => GetProfileDashboardUseCase(sl()))
    ..registerLazySingleton(() => GetProfileDetailedStatsUseCase(sl()))
    ..registerLazySingleton(() => UpdateProfileUseCase(sl()))
    ..registerLazySingleton(() => GetWalletUseCase(sl()))
    ..registerLazySingleton(() => PurchaseSimulatedCoinsUseCase(sl()))
    // Media & Offline Sync
    ..registerLazySingleton(() => UploadImageMediaUseCase(sl()))
    ..registerLazySingleton(() => SyncOfflineProgressUseCase(sl()))
    // Online Battles («Поля битвы»)
    ..registerLazySingleton(() => GetBattlefieldsUseCase(sl()))
    ..registerLazySingleton(() => GetBattlefieldDetailUseCase(sl()))
    ..registerLazySingleton(() => CreateBattlefieldUseCase(sl()))
    ..registerLazySingleton(() => UpdateBattlefieldUseCase(sl()))
    ..registerLazySingleton(() => DeleteBattlefieldUseCase(sl()))
    ..registerLazySingleton(() => GetBattleAiConfigUseCase(sl()))
    ..registerLazySingleton(() => GenerateBattleQuestionsUseCase(sl()))
    ..registerLazySingleton(() => GetPublicBattleRoomsUseCase(sl()))
    ..registerLazySingleton(() => CreateBattleRoomUseCase(sl()))
    ..registerLazySingleton(() => CheckBattleRoomUseCase(sl()));

  // --- 5. BLoCs & Cubits ---
  sl
    ..registerFactory<NavigationCubit>(NavigationCubit.new)
    ..registerFactory<SettingsBloc>(
      () => SettingsBloc(
        repository: sl(),
        updateThemeMode: sl(),
        updateLocale: sl(),
        updateReminderSettings: sl(),
      ),
    )
    ..registerFactory<AuthBloc>(
      () => AuthBloc(
        repository: sl(),
        loginUseCase: sl(),
        registerUseCase: sl(),
        guestLoginUseCase: sl(),
        getCurrentUserUseCase: sl(),
        bindEmailUseCase: sl(),
        forgotPasswordUseCase: sl(),
        resetPasswordUseCase: sl(),
        logoutUseCase: sl(),
        updateProfileUseCase: sl<UpdateProfileUseCase>(),
        changePasswordUseCase: sl<ChangePasswordUseCase>(),
      ),
    )
    ..registerFactory<CoursesFeedBloc>(
      () => CoursesFeedBloc(
        getCoursesFeed: sl(),
        toggleCourseBookmark: sl(),
        mistakesRepository: sl(),
      ),
    )
    ..registerFactory<CourseDetailBloc>(
      () => CourseDetailBloc(repository: sl()),
    )
    ..registerFactory<LessonPlayerBloc>(
      () => LessonPlayerBloc(repository: sl()),
    )
    ..registerLazySingleton(() => LoadCourseForEditUseCase(sl()))
    ..registerLazySingleton(() => SaveCourseUseCase(sl()))
    ..registerFactory<CourseEditorBloc>(
      () => CourseEditorBloc(loadCourseForEdit: sl(), saveCourse: sl()),
    )
    ..registerFactory<AiCourseBloc>(
      () => AiCourseBloc(
        getAiConfig: sl(),
        generateAiCourse: sl(),
        createCourse: sl(),
      ),
    )
    ..registerFactory<FoldersBloc>(() => FoldersBloc(repository: sl()))
    ..registerFactory<ModuleDetailBloc>(
      () => ModuleDetailBloc(
        repository: sl(),
        preferencesStorage: sl(),
      ),
    )
    ..registerFactory<ModuleEditorBloc>(
      () => ModuleEditorBloc(repository: sl()),
    )
    ..registerFactory<SmartImportBloc>(() => SmartImportBloc(repository: sl()))
    ..registerFactory<QuizletStudyBloc>(
      () => QuizletStudyBloc(repository: sl()),
    )
    ..registerFactory<MistakesWorkoutBloc>(
      () => MistakesWorkoutBloc(
        getMistakesQueue: sl(),
        completeSession: sl(),
      ),
    )
    ..registerFactory<ProfileBloc>(
      () => ProfileBloc(
        getDashboard: sl(),
        updateProfile: sl(),
        getDetailedStats: sl(),
      ),
    )
    ..registerFactory<WalletBloc>(
      () => WalletBloc(
        getWallet: sl(),
        purchaseSimulatedCoins: sl(),
      ),
    )
    ..registerFactory<OfflineSyncBloc>(
      () => OfflineSyncBloc(
        repository: sl(),
        syncOfflineProgress: sl(),
        uploadImageMedia: sl(),
      ),
    )
    ..registerFactory<BattlesHubBloc>(
      () => BattlesHubBloc(
        getPublicRooms: sl(),
        getBattlefields: sl(),
        checkRoom: sl(),
      ),
    )
    ..registerFactory<BattlefieldDetailBloc>(
      () => BattlefieldDetailBloc(
        getDetail: sl(),
        createRoom: sl(),
        deleteBattlefield: sl(),
      ),
    )
    ..registerFactory<BattlefieldEditorBloc>(
      () => BattlefieldEditorBloc(
        getDetail: sl(),
        createBattlefield: sl(),
        updateBattlefield: sl(),
        getAiConfig: sl(),
        generateQuestions: sl(),
      ),
    )
    ..registerFactory<BattleRoomBloc>(
      () => BattleRoomBloc(repository: sl()),
    );
}
