import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/security/rate_limiter.dart';
import '../data/auth_repository.dart';
import '../models/enums.dart';
import '../models/profile.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository) {
    _subscription = _repository.changes.listen((_) => _sync());
    _sync();
  }

  final AuthRepository _repository;
  StreamSubscription<void>? _subscription;
  UserProfile? _profile;
  bool _loading = false;
  bool _initialized = false;
  String? _error;

  UserProfile? get profile => _profile;
  bool get loading => _loading;
  bool get initialized => _initialized;
  String? get error => _error;
  bool get isAuthenticated => _profile != null;
  bool get isDemo => _repository.isDemo;
  bool get isAdmin => _profile?.isAdmin ?? false;
  bool get canModerate => _profile?.canModerate ?? false;
  bool get canContribute => _profile?.canContribute ?? false;
  UserRole get role => _profile?.role ?? UserRole.user;

  Future<void> _sync() async {
    try {
      final profile = await _repository.currentUser();
      _profile = profile;
    } catch (error) {
      debugPrint('Falha ao sincronizar sessao: $error');
      _profile = null;
    } finally {
      _initialized = true;
      notifyListeners();
    }
  }

  Future<bool> signIn({required String email, required String password}) async {
    final rateKey = 'auth:signin:${email.trim().toLowerCase()}';
    if (!appRateLimiter.tryConsume(
      rateKey,
      maxAttempts: 5,
      window: const Duration(minutes: 1),
    )) {
      _error = 'Muitas tentativas de login. Aguarde um minuto e tente de novo.';
      notifyListeners();
      return false;
    }
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _profile = await _repository.signIn(email: email, password: password);
      appRateLimiter.reset(rateKey);
      _loading = false;
      notifyListeners();
      return true;
    } on AuthException catch (error) {
      _error = _mapError(error.message);
    } catch (error) {
      _error =
          'Nao foi possivel entrar. Verifique sua conexao e tente de novo.';
      debugPrint('Erro no login: $error');
    }
    _loading = false;
    notifyListeners();
    return false;
  }

  Future<bool> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final rateKey = 'auth:signup:${email.trim().toLowerCase()}';
    if (!appRateLimiter.tryConsume(
      rateKey,
      maxAttempts: 3,
      window: const Duration(minutes: 10),
    )) {
      _error = 'Muitas tentativas de cadastro. Aguarde alguns minutos.';
      notifyListeners();
      return false;
    }
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _profile = await _repository.signUp(
        fullName: fullName,
        email: email,
        password: password,
      );
      _loading = false;
      notifyListeners();
      return true;
    } on AuthException catch (error) {
      _error = _mapError(error.message);
    } catch (error) {
      _error =
          'Nao foi possivel criar a conta. Verifique sua conexao e tente de novo.';
      debugPrint('Erro no cadastro: $error');
    }
    _loading = false;
    notifyListeners();
    return false;
  }

  Future<void> signInDemo({UserRole role = UserRole.admin}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _profile = await _repository.demoSignIn(role: role);
    } catch (error) {
      _error = 'Modo demonstracao indisponivel: $error';
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> signOut() async {
    await _repository.signOut();
    _profile = null;
    _error = null;
    notifyListeners();
  }

  Future<bool> updateProfile({String? fullName, String? phone}) async {
    final current = _profile;
    if (current == null) return false;
    _loading = true;
    notifyListeners();
    try {
      final updated = current.copyWith(fullName: fullName, phone: phone);
      await _repository.updateProfile(updated);
      _profile = updated;
      _loading = false;
      notifyListeners();
      return true;
    } catch (error) {
      _error = 'Nao foi possivel atualizar o perfil.';
      debugPrint('Erro ao atualizar perfil: $error');
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  String _mapError(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('invalid login credentials')) {
      return 'E-mail ou senha incorretos.';
    }
    if (lower.contains('already registered') ||
        lower.contains('already been registered')) {
      return 'Este e-mail ja possui uma conta.';
    }
    if (lower.contains('email not confirmed')) {
      return 'Confirme seu e-mail antes de entrar.';
    }
    if (lower.contains('rate limit')) {
      return 'Muitas tentativas. Aguarde alguns instantes.';
    }
    return message;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    unawaited(_repository.dispose());
    super.dispose();
  }
}
