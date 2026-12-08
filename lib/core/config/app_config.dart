class AppConfig {
  AppConfig._();

  static const String appName = 'Barreiras Cultura';
  static const String appTagline = 'Memoria, arte e identidade do oeste baiano';
  static const String appDescription =
      'Plataforma digital de documentacao, preservacao e divulgacao da cultura de Barreiras, Bahia.';

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );
  static const String supabaseSchema = String.fromEnvironment(
    'SUPABASE_SCHEMA',
    defaultValue: 'cultura',
  );
  static const bool forceDemoMode = bool.fromEnvironment('APP_DEMO_MODE');

  static const String mediaBucket = 'cultura-media';

  static bool get hasSupabaseCredentials =>
      supabaseUrl.trim().isNotEmpty && supabaseAnonKey.trim().isNotEmpty;

  static bool get demoMode => forceDemoMode || !hasSupabaseCredentials;

  static const double barreirasLatitude = -12.1446;
  static const double barreirasLongitude = -44.9968;
}
