import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/validators.dart';
import '../../../models/enums.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/catalog_provider.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/custom_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit(AuthProvider auth) async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await auth.signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
    if (!mounted || !ok) return;
    await context.read<CatalogProvider>().refreshUserData();
    if (!mounted) return;
    _finish();
  }

  Future<void> _demo(AuthProvider auth, {bool admin = true}) async {
    await auth.signInDemo(role: admin ? UserRole.admin : UserRole.contributor);
    if (!mounted) return;
    await context.read<CatalogProvider>().refreshUserData();
    if (!mounted) return;
    _finish();
  }

  void _finish() {
    final from = GoRouterState.of(context).uri.queryParameters['from'];
    if (from != null && from.isNotEmpty) {
      final decoded = Uri.decodeComponent(from);
      if (decoded.startsWith('/')) {
        context.go(decoded);
        return;
      }
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
          icon: const Icon(Icons.close_rounded),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 30),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(
                      child: BrandLogo(
                        size: 88,
                        showName: true,
                        showTagline: true,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'Entrar no acervo',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Acesse sua conta para favoritar registros, enviar contribuições e acompanhar a moderação.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.secondaryText,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (auth.error != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.error.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              color: AppColors.error,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                auth.error!,
                                style: const TextStyle(
                                  color: AppColors.error,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: auth.clearError,
                              child: const Icon(
                                Icons.close_rounded,
                                color: AppColors.error,
                                size: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    CustomTextField(
                      label: 'E-mail',
                      hint: 'seu@email.com',
                      leadingIcon: Icons.email_outlined,
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.email,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    CustomTextField(
                      label: 'Senha',
                      hint: 'Sua senha',
                      leadingIcon: Icons.lock_outline_rounded,
                      trailingIcon: _obscure
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      obscureText: _obscure,
                      controller: _passwordController,
                      onTrailingTap: () => setState(() => _obscure = !_obscure),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Informe sua senha'
                          : null,
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton(
                      onPressed: auth.loading ? null : () => _submit(auth),
                      child: auth.loading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Entrar'),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () => context.push('/registro'),
                      child: const Text('Criar uma conta'),
                    ),
                    if (auth.isDemo) ...[
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              'DEMONSTRACAO',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: AppColors.brandGreenLight,
                                    letterSpacing: 1.4,
                                  ),
                            ),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        onPressed: auth.loading ? null : () => _demo(auth),
                        icon: const Icon(Icons.shield_outlined, size: 18),
                        label: const Text('Entrar como administrador demo'),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: auth.loading
                            ? null
                            : () => _demo(auth, admin: false),
                        icon: const Icon(Icons.edit_note_rounded, size: 18),
                        label: const Text('Entrar como colaborador demo'),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'O modo demonstração não usa o Supabase. Os dados são de exemplo.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.hint, fontSize: 10),
                      ),
                    ],
                    const SizedBox(height: 24),
                    Text(
                      'Ao entrar, você concorda em contribuir com respeito e '
                      'responsabilidade para o acervo cultural de Barreiras.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.hint,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
