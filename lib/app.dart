import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'data/auth_repository.dart';
import 'data/culture_repository.dart';
import 'data/demo_auth_repository.dart';
import 'data/demo_culture_repository.dart';
import 'data/supabase_auth_repository.dart';
import 'data/supabase_culture_repository.dart';
import 'providers/admin_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/catalog_provider.dart';
import 'providers/navigation_provider.dart';
import 'providers/submission_provider.dart';
import 'router/app_router.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthRepository authRepository = AppConfig.demoMode
        ? DemoAuthRepository()
        : SupabaseAuthRepository();
    final CultureRepository cultureRepository = AppConfig.demoMode
        ? DemoCultureRepository()
        : SupabaseCultureRepository();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(authRepository)),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ChangeNotifierProvider(
          create: (context) =>
              CatalogProvider(cultureRepository, context.read<AuthProvider>()),
        ),
        ChangeNotifierProvider(
          create: (context) => SubmissionProvider(
            cultureRepository,
            context.read<AuthProvider>(),
            context.read<CatalogProvider>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => AdminProvider(
            cultureRepository,
            context.read<AuthProvider>(),
            context.read<CatalogProvider>(),
          ),
        ),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, auth, _) => _RouterHost(auth: auth),
      ),
    );
  }
}

class _RouterHost extends StatefulWidget {
  const _RouterHost({required this.auth});

  final AuthProvider auth;

  @override
  State<_RouterHost> createState() => _RouterHostState();
}

class _RouterHostState extends State<_RouterHost> {
  late final GoRouter _router = AppRouter.create(widget.auth);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CatalogProvider>().loadIfNeeded();
    });
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.lightTheme,
      themeMode: ThemeMode.light,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: _router,
    );
  }
}
