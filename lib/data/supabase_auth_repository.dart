import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/enums.dart';
import '../models/profile.dart';
import 'auth_repository.dart';
import 'supabase_service.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseClient get _client => SupabaseService.instance.client;

  @override
  bool get isDemo => false;

  @override
  Stream<void> get changes =>
      _client.auth.onAuthStateChange.map<void>((_) {});

  @override
  Future<UserProfile?> currentUser() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    return _loadProfile(user);
  }

  @override
  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    final user = response.user;
    if (user == null) {
      throw const AuthException('Nao foi possivel entrar com estas credenciais.');
    }
    return _loadProfile(user);
  }

  @override
  Future<UserProfile> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    var response = await _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {'full_name': fullName.trim()},
    );
    if (response.user == null) {
      throw const AuthException('Nao foi possivel criar a conta.');
    }
    if (response.session == null) {
      response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
    }
    final user = response.user!;
    await _ensureProfile(user, fullName: fullName.trim());
    return _loadProfile(user, fullName: fullName.trim());
  }

  Future<UserProfile> _loadProfile(
    User user, {
    String? fullName,
  }) async {
    final row = await _client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();
    if (row != null) return UserProfile.fromJson(row);
    await _ensureProfile(user, fullName: fullName);
    final created = await _client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();
    if (created != null) return UserProfile.fromJson(created);
    return UserProfile(
      id: user.id,
      fullName: fullName ??
          (user.userMetadata?['full_name']?.toString() ??
              user.email ??
              'Visitante'),
      email: user.email ?? '',
      role: UserRole.user,
    );
  }

  Future<void> _ensureProfile(User user, {String? fullName}) async {
    final name = fullName ??
        user.userMetadata?['full_name']?.toString() ??
        user.email?.split('@').first ??
        'Visitante';
    await _client.from('profiles').upsert({
      'id': user.id,
      'full_name': name,
      'email': user.email,
      'role': UserRole.user.wire,
    }, onConflict: 'id');
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  @override
  Future<UserProfile> demoSignIn({UserRole role = UserRole.admin}) {
    throw UnsupportedError('Login demonstrativo indisponivel com Supabase.');
  }

  @override
  Future<void> updateProfile(UserProfile profile) async {
    await _client.from('profiles').update({
      'full_name': profile.fullName,
      'phone': profile.phone,
      'avatar_url': profile.avatarUrl,
    }).eq('id', profile.id);
  }

  @override
  Future<void> dispose() async {}
}
