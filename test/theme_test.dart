import 'package:barreiras_cultura/core/theme/app_colors.dart';
import 'package:barreiras_cultura/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppColors.use(AppPalette.carnaval);
  });

  tearDown(() {
    AppColors.use(AppPalette.carnaval);
  });

  test('tema padrao e carnaval e o botao alterna para o classico', () async {
    final provider = ThemeProvider();
    expect(provider.mode, AppThemeMode.carnaval);
    expect(provider.isCarnaval, isTrue);
    expect(AppColors.palette, same(AppPalette.carnaval));
    expect(AppColors.background, AppPalette.carnaval.background);
    expect(AppColors.primary, AppPalette.carnaval.primary);

    await provider.setMode(AppThemeMode.classic);
    expect(provider.isCarnaval, isFalse);
    expect(AppColors.palette, same(AppPalette.classic));
    expect(AppColors.background, AppPalette.classic.background);
    expect(AppColors.primary, AppPalette.classic.primary);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(ThemeProvider.prefsKey), 'classic');

    await provider.toggle();
    expect(provider.mode, AppThemeMode.carnaval);
    expect(AppColors.palette, same(AppPalette.carnaval));
    provider.dispose();
  });

  test('restaura o tema salvo no aparelho', () async {
    SharedPreferences.setMockInitialValues({ThemeProvider.prefsKey: 'classic'});
    expect(await ThemeProvider.readSavedMode(), AppThemeMode.classic);

    SharedPreferences.setMockInitialValues({
      ThemeProvider.prefsKey: 'carnaval',
    });
    expect(await ThemeProvider.readSavedMode(), AppThemeMode.carnaval);

    SharedPreferences.setMockInitialValues({});
    expect(await ThemeProvider.readSavedMode(), AppThemeMode.carnaval);
  });

  test(
    'paleta carnaval deixa o scaffold transparente para o fundo animado',
    () {
      expect(AppPalette.carnaval.background, Colors.transparent);
      expect(AppPalette.carnaval.isCarnaval, isTrue);
      expect(AppPalette.classic.background, isNot(Colors.transparent));
      expect(AppPalette.classic.isCarnaval, isFalse);
    },
  );
}
