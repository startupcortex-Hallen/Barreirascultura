import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Identidade Barreiras Cultura: azul, verde, vermelho e branco.
  static const Color brandBlue = Color(0xFF1E88E5);
  static const Color brandBlueDeep = Color(0xFF0D47A1);
  static const Color brandGreen = Color(0xFF1B5E20);
  static const Color brandGreenLight = Color(0xFF2E7D32);
  static const Color brandGreenSoft = Color(0xFF81C784);
  static const Color brandRed = Color(0xFFC62828);
  static const Color brandWhite = Color(0xFFF7F9FC);
  static const Color brandSand = Color(0xFFF3E7D3);

  // Superfícies claras: branco misturado com azul da marca.
  static const Color background = Color(0xFFF4F7FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFE8F0F9);
  static const Color overlay = Color(0xCC0A1E30);

  static const Color primary = brandBlue;
  static const Color onPrimary = Colors.white;
  static const Color primaryContainer = Color(0xFFDCEBFA);
  static const Color onPrimaryContainer = brandBlueDeep;

  static const Color secondary = brandGreenLight;
  static const Color onSecondary = Colors.white;
  static const Color secondaryContainer = Color(0xFFDFF0E0);
  static const Color onSecondaryContainer = brandGreen;

  static const Color accent = brandRed;
  static const Color onAccent = Colors.white;

  static const Color onBackground = Color(0xFF0F2639);
  static const Color secondaryBackground = surfaceVariant;

  static const Color onSurface = Color(0xFF13293D);
  static const Color onSurfaceVariant = Color(0xFF46607A);

  static const Color primaryText = Color(0xFF102639);
  static const Color secondaryText = Color(0xFF4F6579);
  static const Color hint = Color(0xFF7B8FA2);

  static const Color outline = Color(0xFFD5E1EC);
  static const Color divider = Color(0xFFE3EBF3);

  static const Color success = Color(0xFF2E7D32);
  static const Color onSuccess = Colors.white;
  static const Color warning = Color(0xFFB26A00);
  static const Color onWarning = Colors.white;
  static const Color error = Color(0xFFC62828);
  static const Color onError = Colors.white;
  static const Color info = brandBlue;
  static const Color onInfo = Colors.white;

  static const Color fullContrast = Colors.white;
  static const Color transparent = Color(0x00000000);

  // Aliases mantidos por compatibilidade com ThemeColors.
  static const Color darkBackground = background;
  static const Color darkSurface = surface;
  static const Color darkPrimary = primary;
  static const Color darkOnPrimary = onPrimary;
  static const Color darkPrimaryContainer = primaryContainer;
  static const Color darkOnPrimaryContainer = onPrimaryContainer;
  static const Color darkSecondary = secondary;
  static const Color darkOnSecondary = onSecondary;
  static const Color darkSecondaryContainer = secondaryContainer;
  static const Color darkOnSecondaryContainer = onSecondaryContainer;
  static const Color darkAccent = accent;
  static const Color darkOnAccent = onAccent;
  static const Color darkBackgroundAlt = surface;
  static const Color darkOnBackground = onBackground;
  static const Color darkOnSurface = onSurface;
  static const Color darkSurfaceVariant = surfaceVariant;
  static const Color darkOnSurfaceVariant = onSurfaceVariant;
  static const Color darkPrimaryText = primaryText;
  static const Color darkSecondaryText = secondaryText;
  static const Color darkHint = hint;
  static const Color darkOutline = outline;
  static const Color darkDivider = divider;
  static const Color darkSuccess = success;
  static const Color darkOnSuccess = onSuccess;
  static const Color darkWarning = warning;
  static const Color darkOnWarning = onWarning;
  static const Color darkError = error;
  static const Color darkOnError = onError;
  static const Color darkInfo = info;
  static const Color darkOnInfo = onInfo;
  static const Color darkFullContrast = fullContrast;

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [brandBlueDeep, brandGreen, brandRed],
  );

  static const LinearGradient menuGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [brandBlueDeep, brandBlue],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.transparent, overlay, overlay],
    stops: [0.35, 0.78, 1],
  );
}
