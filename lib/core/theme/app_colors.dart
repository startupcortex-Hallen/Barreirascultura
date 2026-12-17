import 'package:flutter/material.dart';

/// Paleta completa do aplicativo. A paleta clássica mantém a identidade
/// azul/verde/vermelho; a paleta carnaval veste o app com as cores do
/// Barreiras Folia (tinta, ameixa, magenta, laranja, ouro e turquesa).
@immutable
class AppPalette {
  const AppPalette({
    required this.isCarnaval,
    required this.brandBlue,
    required this.brandBlueDeep,
    required this.brandGreen,
    required this.brandGreenLight,
    required this.brandGreenSoft,
    required this.brandRed,
    required this.brandWhite,
    required this.brandSand,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.overlay,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.accent,
    required this.onAccent,
    required this.onBackground,
    required this.secondaryBackground,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.primaryText,
    required this.secondaryText,
    required this.hint,
    required this.outline,
    required this.divider,
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
    required this.error,
    required this.onError,
    required this.info,
    required this.onInfo,
    required this.fullContrast,
    required this.brandGradient,
    required this.menuGradient,
    required this.heroGradient,
  });

  final bool isCarnaval;

  final Color brandBlue;
  final Color brandBlueDeep;
  final Color brandGreen;
  final Color brandGreenLight;
  final Color brandGreenSoft;
  final Color brandRed;
  final Color brandWhite;
  final Color brandSand;

  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color overlay;

  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;

  final Color secondary;
  final Color onSecondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;

  final Color accent;
  final Color onAccent;

  final Color onBackground;
  final Color secondaryBackground;

  final Color onSurface;
  final Color onSurfaceVariant;

  final Color primaryText;
  final Color secondaryText;
  final Color hint;

  final Color outline;
  final Color divider;

  final Color success;
  final Color onSuccess;
  final Color warning;
  final Color onWarning;
  final Color error;
  final Color onError;
  final Color info;
  final Color onInfo;

  final Color fullContrast;

  final LinearGradient brandGradient;
  final LinearGradient menuGradient;
  final LinearGradient heroGradient;

  /// Identidade clássica Barreiras Cultura: azul, verde, vermelho e branco.
  static const AppPalette classic = AppPalette(
    isCarnaval: false,
    brandBlue: Color(0xFF1E88E5),
    brandBlueDeep: Color(0xFF0D47A1),
    brandGreen: Color(0xFF1B5E20),
    brandGreenLight: Color(0xFF2E7D32),
    brandGreenSoft: Color(0xFF81C784),
    brandRed: Color(0xFFC62828),
    brandWhite: Color(0xFFF7F9FC),
    brandSand: Color(0xFFF3E7D3),
    background: Color(0xFFF4F7FB),
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFE8F0F9),
    overlay: Color(0xCC0A1E30),
    primary: Color(0xFF1E88E5),
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFDCEBFA),
    onPrimaryContainer: Color(0xFF0D47A1),
    secondary: Color(0xFF2E7D32),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFDFF0E0),
    onSecondaryContainer: Color(0xFF1B5E20),
    accent: Color(0xFFC62828),
    onAccent: Colors.white,
    onBackground: Color(0xFF0F2639),
    secondaryBackground: Color(0xFFE8F0F9),
    onSurface: Color(0xFF13293D),
    onSurfaceVariant: Color(0xFF46607A),
    primaryText: Color(0xFF102639),
    secondaryText: Color(0xFF4F6579),
    hint: Color(0xFF7B8FA2),
    outline: Color(0xFFD5E1EC),
    divider: Color(0xFFE3EBF3),
    success: Color(0xFF2E7D32),
    onSuccess: Colors.white,
    warning: Color(0xFFB26A00),
    onWarning: Colors.white,
    error: Color(0xFFC62828),
    onError: Colors.white,
    info: Color(0xFF1E88E5),
    onInfo: Colors.white,
    fullContrast: Colors.white,
    brandGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF0D47A1), Color(0xFF1B5E20), Color(0xFFC62828)],
    ),
    menuGradient: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [Color(0xFF0D47A1), Color(0xFF1E88E5)],
    ),
    heroGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Colors.transparent, Color(0xCC0A1E30), Color(0xCC0A1E30)],
      stops: [0.35, 0.78, 1],
    ),
  );

  /// Barreiras Folia: tinta profunda com magenta, laranja, ouro e turquesa.
  static const AppPalette carnaval = AppPalette(
    isCarnaval: true,
    brandBlue: Color(0xFFFF2E88),
    brandBlueDeep: Color(0xFF100514),
    brandGreen: Color(0xFF14D8C4),
    brandGreenLight: Color(0xFF2BE6D6),
    brandGreenSoft: Color(0xFFFFD23F),
    brandRed: Color(0xFFFF7A18),
    brandWhite: Color(0xFFFFF8EE),
    brandSand: Color(0xFF3A154A),
    background: Color(0x00000000),
    surface: Color(0xFF1B0A24),
    surfaceVariant: Color(0xFF2C1238),
    overlay: Color(0xE6100514),
    primary: Color(0xFFFF2E88),
    onPrimary: Colors.white,
    primaryContainer: Color(0xFF3A154A),
    onPrimaryContainer: Color(0xFFFFE4A3),
    secondary: Color(0xFF14D8C4),
    onSecondary: Color(0xFF04201E),
    secondaryContainer: Color(0xFF123B3B),
    onSecondaryContainer: Color(0xFFB8FFF5),
    accent: Color(0xFFFFD23F),
    onAccent: Color(0xFF1B0A24),
    onBackground: Color(0xFFFFF8EE),
    secondaryBackground: Color(0xFF2C1238),
    onSurface: Color(0xFFFFF8EE),
    onSurfaceVariant: Color(0xFFC9B7D6),
    primaryText: Color(0xFFFFF8EE),
    secondaryText: Color(0xFFC4B1D0),
    hint: Color(0xFF9382A0),
    outline: Color(0x33FFFFFF),
    divider: Color(0x1FFFFFFF),
    success: Color(0xFF6EE7A8),
    onSuccess: Color(0xFF06281A),
    warning: Color(0xFFFFC857),
    onWarning: Color(0xFF2B1600),
    error: Color(0xFFFF5C7A),
    onError: Colors.white,
    info: Color(0xFF5AD8FF),
    onInfo: Color(0xFF06222E),
    fullContrast: Colors.white,
    brandGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFF2E88), Color(0xFFFF7A18), Color(0xFFFFD23F)],
    ),
    menuGradient: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [Color(0xFF1B0A24), Color(0xFF5A1138)],
    ),
    heroGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Colors.transparent, Color(0xE6100514), Color(0xE6100514)],
      stops: [0.35, 0.78, 1],
    ),
  );
}

/// Tokens de cor usados pelos widgets. Os valores seguem a paleta ativa,
/// alternada em tempo de execução pelo ThemeProvider.
class AppColors {
  AppColors._();

  static AppPalette _palette = AppPalette.classic;

  static AppPalette get palette => _palette;

  static void use(AppPalette palette) {
    _palette = palette;
  }

  static Color get brandBlue => _palette.brandBlue;
  static Color get brandBlueDeep => _palette.brandBlueDeep;
  static Color get brandGreen => _palette.brandGreen;
  static Color get brandGreenLight => _palette.brandGreenLight;
  static Color get brandGreenSoft => _palette.brandGreenSoft;
  static Color get brandRed => _palette.brandRed;
  static Color get brandWhite => _palette.brandWhite;
  static Color get brandSand => _palette.brandSand;

  static Color get background => _palette.background;
  static Color get surface => _palette.surface;
  static Color get surfaceVariant => _palette.surfaceVariant;
  static Color get overlay => _palette.overlay;

  static Color get primary => _palette.primary;
  static Color get onPrimary => _palette.onPrimary;
  static Color get primaryContainer => _palette.primaryContainer;
  static Color get onPrimaryContainer => _palette.onPrimaryContainer;

  static Color get secondary => _palette.secondary;
  static Color get onSecondary => _palette.onSecondary;
  static Color get secondaryContainer => _palette.secondaryContainer;
  static Color get onSecondaryContainer => _palette.onSecondaryContainer;

  static Color get accent => _palette.accent;
  static Color get onAccent => _palette.onAccent;

  static Color get onBackground => _palette.onBackground;
  static Color get secondaryBackground => _palette.secondaryBackground;

  static Color get onSurface => _palette.onSurface;
  static Color get onSurfaceVariant => _palette.onSurfaceVariant;

  static Color get primaryText => _palette.primaryText;
  static Color get secondaryText => _palette.secondaryText;
  static Color get hint => _palette.hint;

  static Color get outline => _palette.outline;
  static Color get divider => _palette.divider;

  static Color get success => _palette.success;
  static Color get onSuccess => _palette.onSuccess;
  static Color get warning => _palette.warning;
  static Color get onWarning => _palette.onWarning;
  static Color get error => _palette.error;
  static Color get onError => _palette.onError;
  static Color get info => _palette.info;
  static Color get onInfo => _palette.onInfo;

  static Color get fullContrast => _palette.fullContrast;
  static Color get transparent => const Color(0x00000000);

  static LinearGradient get brandGradient => _palette.brandGradient;
  static LinearGradient get menuGradient => _palette.menuGradient;
  static LinearGradient get heroGradient => _palette.heroGradient;

  // Aliases mantidos por compatibilidade com ThemeColors.
  static Color get darkBackground => background;
  static Color get darkSurface => surface;
  static Color get darkPrimary => primary;
  static Color get darkOnPrimary => onPrimary;
  static Color get darkPrimaryContainer => primaryContainer;
  static Color get darkOnPrimaryContainer => onPrimaryContainer;
  static Color get darkSecondary => secondary;
  static Color get darkOnSecondary => onSecondary;
  static Color get darkSecondaryContainer => secondaryContainer;
  static Color get darkOnSecondaryContainer => onSecondaryContainer;
  static Color get darkAccent => accent;
  static Color get darkOnAccent => onAccent;
  static Color get darkBackgroundAlt => surface;
  static Color get darkOnBackground => onBackground;
  static Color get darkOnSurface => onSurface;
  static Color get darkSurfaceVariant => surfaceVariant;
  static Color get darkOnSurfaceVariant => onSurfaceVariant;
  static Color get darkPrimaryText => primaryText;
  static Color get darkSecondaryText => secondaryText;
  static Color get darkHint => hint;
  static Color get darkOutline => outline;
  static Color get darkDivider => divider;
  static Color get darkSuccess => success;
  static Color get darkOnSuccess => onSuccess;
  static Color get darkWarning => warning;
  static Color get darkOnWarning => onWarning;
  static Color get darkError => error;
  static Color get darkOnError => onError;
  static Color get darkInfo => info;
  static Color get darkOnInfo => onInfo;
  static Color get darkFullContrast => fullContrast;
}
