import 'dart:async';

import '../models/enums.dart';
import '../models/profile.dart';
import 'auth_repository.dart';

class DemoAuthRepository implements AuthRepository {
  final _controller = StreamController<void>.broadcast();
  UserProfile? _current;

  @override
  bool get isDemo => true;

  @override
  Stream<void> get changes => _controller.stream;

  @override
  Future<UserProfile?> currentUser() async => _current;

  @override
  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final role = normalized == 'admin@barreirascultura.demo'
        ? UserRole.admin
        : normalized == 'gestor@barreirascultura.demo'
            ? UserRole.entityManager
            : UserRole.contributor;
    final name = switch (role) {
      UserRole.admin => 'Administrador Cultural',
      UserRole.entityManager => 'Gestor de Entidade',
      _ => 'Colaborador Cultural',
    };
    _current = UserProfile(
      id: 'demo-${role.wire}',
      fullName: name,
      email: normalized.isEmpty ? 'demo@barreirascultura.demo' : normalized,
      role: role,
      createdAt: DateTime.now(),
    );
    _controller.add(null);
    return _current!;
  }

  @override
  Future<UserProfile> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _current = UserProfile(
      id: 'demo-user-${DateTime.now().millisecondsSinceEpoch}',
      fullName: fullName.trim(),
      email: email.trim().toLowerCase(),
      role: UserRole.contributor,
      createdAt: DateTime.now(),
    );
    _controller.add(null);
    return _current!;
  }

  @override
  Future<UserProfile> demoSignIn({UserRole role = UserRole.admin}) async {
    _current = UserProfile(
      id: 'demo-${role.wire}',
      fullName: switch (role) {
        UserRole.admin => 'Administrador Cultural',
        UserRole.moderator => 'Moderador Cultural',
        UserRole.entityManager => 'Gestor de Entidade',
        UserRole.contributor => 'Colaborador Cultural',
        UserRole.user => 'Visitante',
      },
      email: '${role.wire}@barreirascultura.demo',
      role: role,
      createdAt: DateTime.now(),
    );
    _controller.add(null);
    return _current!;
  }

  @override
  Future<void> signOut() async {
    _current = null;
    _controller.add(null);
  }

  @override
  Future<void> updateProfile(UserProfile profile) async {
    _current = profile;
    _controller.add(null);
  }

  @override
  Future<void> dispose() async {
    await _controller.close();
  }
}
