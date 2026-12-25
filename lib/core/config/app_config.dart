class AppConfig {
  static const String appName = 'MINDTRACE';
  static const String tagline = 'OBSERVE DEEPER. THINK SHARPER. BECOME BETTER.';

  /// Passed optionally via `--dart-define=SUPABASE_URL=...`.
  /// Never commit real keys in source control.
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static const String aiEdgeFunctionName = 'mindtrace-mentor';
}
