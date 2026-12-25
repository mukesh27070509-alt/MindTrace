import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mindtrace/core/config/app_config.dart';

/// Safe Supabase wrapper that initializes only when credentials are supplied
/// via `--dart-define`. In demo mode, all methods degrade cleanly without error.
class SupabaseService {
  static bool _initialized = false;

  static bool get isReady => _initialized && AppConfig.isSupabaseConfigured;

  static Future<void> initializeIfConfigured() async {
    if (!AppConfig.isSupabaseConfigured || _initialized) return;
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseAnonKey,
    );
    _initialized = true;
  }

  static SupabaseClient? get client =>
      isReady ? Supabase.instance.client : null;
}
