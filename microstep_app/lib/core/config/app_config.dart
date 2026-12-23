/// Global configuration and runtime environment flags for Microstep.
///
/// Secrets, database URLs, Cloudinary credentials, and LLM API keys NEVER live
/// on the client — they reside strictly on the FastAPI backend.
abstract final class AppConfig {
  /// Base FastAPI URL (override via `--dart-define=API_BASE_URL=https://...`).
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.14.112.227:8000/api/v1',
  );

  /// Render free tier can take ~50s on cold start after inactivity, and AI
  /// 5-lesson generation takes 5–20s. We set 90s timeouts to prevent premature
  /// client-side disconnects during MVP dev & AI requests.
  static const Duration connectTimeout = Duration(seconds: 90);
  static const Duration receiveTimeout = Duration(seconds: 90);
  static const Duration sendTimeout = Duration(seconds: 90);

  /// AI course generation (LLM) can take 20–60s; allow up to 90s before
  /// failing the request on the client.
  static const Duration aiGenerationTimeout = Duration(seconds: 90);

  /// Hive local box names for offline mode (v9).
  static const String coursesBoxName = 'microstep_offline_courses_v9';
  static const String quizletBoxName = 'microstep_offline_quizlet_v9';
  static const String mistakesBoxName = 'microstep_offline_mistakes_v9';
  static const String syncQueueBoxName = 'microstep_offline_sync_queue_v9';

  /// Default smart-import delimiters (v9/v11 Quizlet smart word import).
  static const String defaultTermDelimiter = '[niko]';
  static const String defaultCardDelimiter = '\n';
}
