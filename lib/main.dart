import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/theme/app_colors.dart';
import 'data/supabase_service.dart';
import 'providers/theme_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Color(0xFF0D47A1),
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFF0D47A1),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  final initialThemeMode = await ThemeProvider.readSavedMode();
  AppColors.use(initialThemeMode.palette);
  if (!AppConfig.demoMode) {
    try {
      await SupabaseService.instance.initialize();
    } catch (error) {
      debugPrint('Falha ao inicializar Supabase: $error');
    }
  }
  runApp(App(initialThemeMode: initialThemeMode));
}
