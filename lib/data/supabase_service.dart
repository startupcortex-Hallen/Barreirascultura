import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/app_config.dart';

class SupabaseService {
  SupabaseService._();

  static final SupabaseService instance = SupabaseService._();
  static bool _initialized = false;

  bool get isInitialized => _initialized;

  Future<void> initialize() async {
    if (_initialized || AppConfig.demoMode) return;
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseAnonKey,
      postgrestOptions: const PostgrestClientOptions(
        schema: AppConfig.supabaseSchema,
      ),
    );
    _initialized = true;
  }

  SupabaseClient get client {
    if (!_initialized) {
      throw StateError(
        'Supabase nao configurado. Rode com --dart-define-from-file=.env.',
      );
    }
    return Supabase.instance.client;
  }
}
