import '../config/app_config.dart';

/// Centralized REST API paths matching `docs/api_contract.md` (v11).
/// All paths are relative to `AppConfig.apiBaseUrl` (`/api/v1`).
abstract final class ApiEndpoints {
  // 1. Health
  static const String health = '/health';

  // 2. Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String authGuest = '/auth/guest';
  static const String refresh = '/auth/refresh';
  static const String authMe = '/auth/me';
  static const String bindEmail = '/auth/bind-email';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String changePassword = '/auth/change-password';

  // 3. Profile, XP / Ranks, GitHub Heatmap, Detailed Stats & Simulated Wallet
  static const String profileMe = '/profile/me';
  static const String profileStats = '/profile/stats';
  static const String profileSettings = '/profile/settings';
  static const String wallet = '/wallet';
  static const String walletPurchaseSimulated = '/wallet/purchase-simulated';

  // 4. Home Feed ("Continue" card), Courses, Modules, Bookmarks & 5-Minute Lessons
  static const String courses = '/courses';
  static String courseById(String courseId) => '/courses/$courseId';
  static String courseStructure(String courseId) =>
      '/courses/$courseId/structure';
  static String courseBookmark(String courseId) =>
      '/courses/$courseId/bookmark';
  static String courseEnroll(String courseId) => '/courses/$courseId/enroll';
  static String courseOfflineBundle(String courseId) =>
      '/courses/$courseId/offline-bundle';
  static String courseLessons(String courseId) => '/courses/$courseId/lessons';
  static String lessonById(String courseId, String lessonId) =>
      '/courses/$courseId/lessons/$lessonId';
  static String completeLesson(String courseId, String lessonId) =>
      '/courses/$courseId/lessons/$lessonId/complete';
  static String saveLessonTermsToModule(String courseId, String lessonId) =>
      '/courses/$courseId/lessons/$lessonId/save-terms-to-module';

  // 5. Course Reviews
  static String courseReviews(String courseId) => '/courses/$courseId/reviews';
  static String myCourseReview(String courseId) =>
      '/courses/$courseId/reviews/me';

  // 6. AI Course + Key Terms Generation
  static const String aiConfig = '/ai/config';
  static const String aiGenerateCourse = '/ai/generate-course';
  static const String aiGenerateCourseFromFile =
      '/ai/generate-course-from-file';

  // 7. Quizlet Folders, Modules, 3-Color Mastery & Smart Word Import
  static const String folders = '/folders';
  static String folderById(String folderId) => '/folders/$folderId';
  static String folderSave(String folderId) => '/folders/$folderId/save';

  static const String modules = '/modules';
  static String moduleById(String moduleId) => '/modules/$moduleId';
  static String moduleTerms(String moduleId) => '/modules/$moduleId/terms';
  static String moduleTermById(String moduleId, String termId) =>
      '/modules/$moduleId/terms/$termId';
  static String moduleTermStatus(String moduleId, String termId) =>
      '/modules/$moduleId/terms/$termId/status';
  static String moduleTermFavorite(String moduleId, String termId) =>
      '/modules/$moduleId/terms/$termId/favorite';

  static const String smartImportPreview = '/modules/smart-import/preview';
  static const String smartImportPreviewFile =
      '/modules/smart-import/preview-file';
  static const String smartImportCreate = '/modules/smart-import/create';
  static const String smartImportCreateFile =
      '/modules/smart-import/create-file';
  static String moduleSmartImport(String moduleId) =>
      '/modules/$moduleId/smart-import';
  static String moduleSmartImportFile(String moduleId) =>
      '/modules/$moduleId/smart-import-file';
  static String moduleSessions(String moduleId) =>
      '/modules/$moduleId/sessions';

  // 8. Mistakes Workout («Работа над ошибками»)
  static const String mistakes = '/mistakes';
  static const String mistakesCompleteSession = '/mistakes/complete-session';

  // 9. Media (Cloudinary) & Hive Offline Sync
  static const String mediaUpload = '/media/upload';
  static const String offlineSync = '/sync/offline';

  // 10. Online Battles («Поля битвы»)
  static const String battlefields = '/battles/battlefields';
  static String battlefieldById(String id) => '/battles/battlefields/$id';
  static const String battlesAiConfig = '/battles/ai/config';
  static const String battlesAiGenerateQuestions =
      '/battles/ai/generate-questions';
  static const String battleRooms = '/battles/rooms';
  static const String battleRoomsPublic = '/battles/rooms/public';
  static String battleRoomByCode(String roomCode) =>
      '/battles/rooms/${Uri.encodeComponent(roomCode.trim())}';

  /// Builds the WebSocket URI from `AppConfig.apiBaseUrl` (`http` -> `ws`, `https` -> `wss`).
  static Uri battleRoomWsUri({
    required String roomCode,
    required String accessToken,
    String baseUrl = AppConfig.apiBaseUrl,
  }) {
    final httpUri = Uri.parse(baseUrl.trim());
    final wsScheme = httpUri.scheme == 'https' ? 'wss' : 'ws';
    final cleanPath = httpUri.path.endsWith('/')
        ? httpUri.path.substring(0, httpUri.path.length - 1)
        : httpUri.path;
    final trimmedToken = accessToken.trim();
    return httpUri.replace(
      scheme: wsScheme,
      path: '$cleanPath/battles/ws/${Uri.encodeComponent(roomCode.trim())}',
      queryParameters: {
        if (trimmedToken.isNotEmpty) 'token': trimmedToken,
      },
    );
  }
}
