/// Конфігурація середовища виконання (dev / prod), що передається через --dart-define-from-file (ЛР7)
class AppConfig {
  AppConfig._();

  /// Назва середовища ('dev' або 'prod')
  static const String appEnv = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'dev',
  );

  /// Заголовок застосунку (різний для dev та prod)
  static const String appTitle = String.fromEnvironment(
    'APP_TITLE',
    defaultValue: 'Органайзер домашніх справ [DEV]',
  );

  /// Прапорець діагностичного логування
  static const bool enableLogging = bool.fromEnvironment(
    'ENABLE_LOGGING',
    defaultValue: true,
  );

  /// Частка трасування Sentry (1.0 у dev, 0.2 у prod)
  static const String _sentryRateRaw = String.fromEnvironment(
    'SENTRY_TRACES_SAMPLE_RATE',
    defaultValue: '1.0',
  );

  static double get sentryTracesSampleRate =>
      double.tryParse(_sentryRateRaw) ?? 1.0;

  /// Параметри Supabase Storage
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://joexfxcpipxszsysgomr.supabase.co',
  );

  static const String supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_eja5Rvgn2YIQ5MQHQYgo7A_4z3sHHom',
  );

  static bool get isDev => appEnv == 'dev';
  static bool get isProd => appEnv == 'prod';
}
