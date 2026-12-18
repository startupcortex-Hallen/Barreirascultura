import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/helpers/browser_chrome.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';

enum AppThemeMode {
  classic,
  carnaval;

  String get label => this == AppThemeMode.carnaval ? 'Carnaval' : 'Clássico';

  String get description => this == AppThemeMode.carnaval
      ? 'Tinta, magenta, laranja, ouro e turquesa em movimento.'
      : 'Azul, verde e vermelho da identidade Barreiras Cultura.';

  AppPalette get palette =>
      this == AppThemeMode.carnaval ? AppPalette.carnaval : AppPalette.classic;

  ThemeData get theme => this == AppThemeMode.carnaval
      ? AppTheme.carnavalTheme
      : AppTheme.classicTheme;
}

class ThemeProvider extends ChangeNotifier {
  ThemeProvider({AppThemeMode initialMode = AppThemeMode.carnaval})
    : _mode = initialMode {
    _apply();
  }

  static const prefsKey = 'app_theme_mode_v2';

  AppThemeMode _mode;

  AppThemeMode get mode => _mode;

  bool get isCarnaval => _mode == AppThemeMode.carnaval;

  ThemeData get theme => _mode.theme;

  void _apply() {
    final palette = _mode.palette;
    AppColors.use(palette);
    BrowserChrome.apply(
      colorHex: _hex(palette.brandBlueDeep),
      dark: palette.isCarnaval,
    );
  }

  static String _hex(Color color) {
    final rgb = color.toARGB32() & 0xFFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  static Future<AppThemeMode> readSavedMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(prefsKey);
      if (saved == AppThemeMode.classic.name) return AppThemeMode.classic;
    } catch (error) {
      debugPrint('Falha ao ler tema salvo: $error');
    }
    return AppThemeMode.carnaval;
  }

  Future<void> setMode(AppThemeMode mode) async {
    if (mode == _mode) return;
    _mode = mode;
    _apply();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(prefsKey, mode.name);
    } catch (error) {
      debugPrint('Falha ao salvar tema: $error');
    }
  }

  Future<void> toggle() =>
      setMode(isCarnaval ? AppThemeMode.classic : AppThemeMode.carnaval);
}
