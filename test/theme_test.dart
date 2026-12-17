import 'package:barreiras_cultura/core/theme/app_colors.dart';
import 'package:barreiras_cultura/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppColors.use(AppPalette.classic);
  });

  tearDown(() {
    AppColors.use(AppPalette.classic);
  });

  test(
    'tema padrao e classico e troca para carnaval aplica a paleta global',
    () async {
      final provider = ThemeProvider();
      expect(provider.mode, AppThemeMode.classic);
      expect(provider.isCarnaval, isFalse);
      expect(AppColors.background, AppPalette.classic.background);
      expect(AppColors.primary, AppPalette.classic.primary);

      await provider.setMode(AppThemeMode.carnaval);
      expect(provider.isCarnaval, isTrue);
      expect(AppColors.palette, same(AppPalette.carnaval));
      expect(AppColors.background, AppPalette.carnaval.background);
      expect(AppColors.primary, AppPalette.carnaval.primary);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('app_theme_mode'), 'carnaval');

      await provider.toggle();
      expect(provider.mode, AppThemeMode.classic);
      expect(AppColors.palette, same(AppPalette.classic));
      provider.dispose();
    },
  );

  test('restaura o tema salvo no aparelho', () async {
    SharedPreferences.setMockInitialValues({'app_theme_mode': 'carnaval'});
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
