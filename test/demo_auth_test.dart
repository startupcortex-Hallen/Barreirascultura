import 'package:flutter_test/flutter_test.dart';

import 'package:barreiras_cultura/data/demo_auth_repository.dart';
import 'package:barreiras_cultura/models/enums.dart';

void main() {
  late DemoAuthRepository repository;

  setUp(() {
    repository = DemoAuthRepository();
  });

  tearDown(() async {
    await repository.dispose();
  });

  test('login demo de administrador', () async {
    final profile = await repository.demoSignIn();
    expect(profile.role, UserRole.admin);
    expect(profile.isAdmin, isTrue);
    expect(await repository.currentUser(), isNotNull);
  });

  test('login demo de colaborador', () async {
    final profile = await repository.demoSignIn(role: UserRole.contributor);
    expect(profile.role, UserRole.contributor);
    expect(profile.canModerate, isFalse);
    expect(profile.canContribute, isTrue);
  });

  test('cadastro cria colaborador e logout limpa a sessao', () async {
    final profile = await repository.signUp(
      fullName: 'Nova Pessoa',
      email: 'nova@barreirascultura.demo',
      password: 'Senha1234',
    );
    expect(profile.role, UserRole.contributor);
    await repository.signOut();
    expect(await repository.currentUser(), isNull);
  });
}
