import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

class AppTheme {
  AppTheme._();

  static final ThemeData classicTheme = _build(AppPalette.classic);
  static final ThemeData carnavalTheme = _build(AppPalette.carnaval);

  static ThemeData get lightTheme => classicTheme;
  static ThemeData get darkTheme => carnavalTheme;

  static ThemeData _build(AppPalette palette) {
    final carnaval = palette.isCarnaval;
    final scheme = carnaval
        ? ColorScheme.dark(
            primary: palette.primary,
            onPrimary: palette.onPrimary,
            primaryContainer: palette.primaryContainer,
            onPrimaryContainer: palette.onPrimaryContainer,
            secondary: palette.secondary,
            onSecondary: palette.onSecondary,
            secondaryContainer: palette.secondaryContainer,
            onSecondaryContainer: palette.onSecondaryContainer,
            tertiary: palette.accent,
            onTertiary: palette.onAccent,
            surface: palette.surface,
            onSurface: palette.onSurface,
            surfaceContainerHighest: palette.surfaceVariant,
            onSurfaceVariant: palette.onSurfaceVariant,
            error: palette.error,
            onError: palette.onError,
            outline: palette.outline,
          )
        : ColorScheme.light(
            primary: palette.primary,
            onPrimary: palette.onPrimary,
            primaryContainer: palette.primaryContainer,
            onPrimaryContainer: palette.onPrimaryContainer,
            secondary: palette.secondary,
            onSecondary: palette.onSecondary,
            secondaryContainer: palette.secondaryContainer,
            onSecondaryContainer: palette.onSecondaryContainer,
            tertiary: palette.accent,
            onTertiary: palette.onAccent,
            surface: palette.surface,
            onSurface: palette.onSurface,
            surfaceContainerHighest: palette.surfaceVariant,
            onSurfaceVariant: palette.onSurfaceVariant,
            error: palette.error,
            onError: palette.onError,
            outline: palette.outline,
          );

    final base = ThemeData(
      brightness: carnaval ? Brightness.dark : Brightness.light,
      useMaterial3: true,
      scaffoldBackgroundColor: palette.background,
      colorScheme: scheme,
      dividerTheme: DividerThemeData(
        color: palette.divider,
        thickness: 1,
        space: 1,
      ),
    );

    final textTheme = GoogleFonts.interTextTheme(base.textTheme).copyWith(
      displayLarge: GoogleFonts.inter(
        fontSize: 52,
        fontWeight: FontWeight.w800,
        height: 1.08,
        color: palette.primaryText,
      ),
      displayMedium: GoogleFonts.inter(
        fontSize: 42,
        fontWeight: FontWeight.w800,
        height: 1.1,
        color: palette.primaryText,
      ),
      displaySmall: GoogleFonts.inter(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        height: 1.15,
        color: palette.primaryText,
      ),
      headlineLarge: GoogleFonts.inter(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        height: 1.2,
        color: palette.primaryText,
      ),
      headlineMedium: GoogleFonts.inter(
        fontSize: 25,
        fontWeight: FontWeight.w700,
        height: 1.2,
        color: palette.primaryText,
      ),
      headlineSmall: GoogleFonts.inter(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: palette.primaryText,
      ),
      titleLarge: GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: palette.primaryText,
      ),
      titleMedium: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: palette.primaryText,
      ),
      titleSmall: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: palette.primaryText,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: palette.primaryText,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: palette.primaryText,
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: palette.secondaryText,
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 1.4,
        color: palette.primaryText,
      ),
      labelMedium: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        height: 1.4,
        color: palette.primaryText,
      ),
      labelSmall: GoogleFonts.inter(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        height: 1.4,
        color: palette.secondaryText,
      ),
    );

    final buttonShape = carnaval
        ? const StadiumBorder()
        : RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          );

    return base.copyWith(
      textTheme: textTheme,
      iconTheme: IconThemeData(color: palette.onSurface),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.brandBlueDeep,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actionsIconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w800,
        ),
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(carnaval ? 18 : AppRadius.lg),
          side: BorderSide(color: palette.outline),
        ),
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(carnaval ? 16 : AppRadius.lg),
          borderSide: BorderSide(color: palette.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(carnaval ? 16 : AppRadius.lg),
          borderSide: BorderSide(color: palette.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(carnaval ? 16 : AppRadius.lg),
          borderSide: BorderSide(color: palette.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(carnaval ? 16 : AppRadius.lg),
          borderSide: BorderSide(color: palette.error),
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: palette.hint),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: palette.secondaryText,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.primary,
          foregroundColor: palette.onPrimary,
          elevation: 0,
          shadowColor: carnaval
              ? palette.primary.withValues(alpha: 0.45)
              : Colors.transparent,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: carnaval ? palette.accent : palette.primary,
          side: BorderSide(
            color: (carnaval ? palette.accent : palette.primary).withValues(
              alpha: 0.55,
            ),
          ),
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: carnaval ? palette.accent : palette.primary,
          textStyle: textTheme.labelLarge,
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: palette.surfaceVariant,
        selectedColor: palette.primary,
        secondarySelectedColor: palette.primary,
        checkmarkColor: Colors.white,
        labelStyle: textTheme.labelMedium?.copyWith(
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? palette.onPrimary
                : palette.primaryText,
          ),
        ),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: palette.onPrimary,
        ),
        side: BorderSide(color: palette.outline),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: carnaval ? BorderSide(color: palette.outline) : BorderSide.none,
        ),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surface,
        modalBackgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: palette.outline,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: carnaval
            ? palette.primaryContainer
            : palette.brandBlueDeep,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
        actionTextColor: carnaval ? palette.accent : Colors.white,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(carnaval ? 999 : AppRadius.md),
          side: carnaval ? BorderSide(color: palette.outline) : BorderSide.none,
        ),
      ),
      dividerColor: palette.divider,
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: palette.primary,
        linearTrackColor: palette.surfaceVariant,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.brandBlueDeep,
        surfaceTintColor: Colors.transparent,
        indicatorColor: carnaval
            ? palette.primary.withValues(alpha: 0.24)
            : Colors.white.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            color: selected ? Colors.white : Colors.white70,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? Colors.white : Colors.white70);
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: palette.primary,
        foregroundColor: palette.onPrimary,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: palette.primary,
        selectionColor: palette.primary.withValues(alpha: 0.25),
        selectionHandleColor: palette.primary,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: palette.onSurfaceVariant,
        textColor: palette.onSurface,
      ),
    );
  }
}
