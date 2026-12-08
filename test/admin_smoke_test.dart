import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:barreiras_cultura/data/demo_auth_repository.dart';
import 'package:barreiras_cultura/data/demo_culture_repository.dart';
import 'package:barreiras_cultura/providers/admin_provider.dart';
import 'package:barreiras_cultura/providers/auth_provider.dart';
import 'package:barreiras_cultura/providers/catalog_provider.dart';
import 'package:barreiras_cultura/ui/screens/admin/admin_screen.dart';

void main() {
  testWidgets('painel administrativo abre em modo demo', (tester) async {
    final authRepository = DemoAuthRepository();
    final cultureRepository = DemoCultureRepository();
    final auth = AuthProvider(authRepository);
    await auth.signInDemo();
    final catalog = CatalogProvider(cultureRepository, auth);
    await catalog.load();
    final admin = AdminProvider(cultureRepository, auth, catalog);
    await admin.load();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider.value(value: catalog),
          ChangeNotifierProvider.value(value: admin),
        ],
        child: const MaterialApp(home: AdminScreen()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Painel Barreiras Cultura'), findsOneWidget);
    expect(find.text('Visao geral'), findsOneWidget);
    expect(find.textContaining('Moderacao'), findsOneWidget);
    expect(find.text('Categorias'), findsOneWidget);
    expect(find.text('Usuarios'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    admin.dispose();
    catalog.dispose();
    auth.dispose();
  });
}
