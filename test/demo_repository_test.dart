import 'package:flutter_test/flutter_test.dart';

import 'package:barreiras_cultura/data/demo_culture_repository.dart';
import 'package:barreiras_cultura/models/cultural_entity.dart';
import 'package:barreiras_cultura/models/cultural_project.dart';
import 'package:barreiras_cultura/models/enums.dart';
import 'package:barreiras_cultura/models/media_item.dart';

void main() {
  late DemoCultureRepository repository;

  setUp(() {
    repository = DemoCultureRepository();
  });

  test('carrega as dez areas culturais', () async {
    final categories = await repository.fetchCategories();
    expect(categories, hasLength(10));
    expect(categories.first.name, 'Literatura e Feira de Livros');
    expect(categories.any((category) => category.slug == 'teatro'), isTrue);
  });

  test('carrega as fileiras da home e o acervo de demonstracao', () async {
    final sections = await repository.fetchHomeSections();
    final media = await repository.fetchMedia();
    expect(sections, isNotEmpty);
    expect(media, isNotEmpty);
    expect(
      sections.any((section) => section.title == 'Memorias de Barreiras'),
      isTrue,
    );
  });

  test('filtra entidades e midias por categoria', () async {
    final categories = await repository.fetchCategories();
    final capoeira = categories.firstWhere(
      (category) => category.slug == 'capoeira',
    );
    final entities = await repository.fetchEntities(categoryId: capoeira.id);
    final media = await repository.fetchMedia(categoryId: capoeira.id);
    expect(entities, isNotEmpty);
    expect(media, isNotEmpty);
  });

  test('favoritos sao isolados por usuario', () async {
    await repository.setFavorite(
      userId: 'u1',
      mediaId: 'media-roda-raizes',
      favorite: true,
    );
    expect(
      await repository.fetchFavoriteIds('u1'),
      contains('media-roda-raizes'),
    );
    expect(await repository.fetchFavoriteIds('u2'), isEmpty);
  });

  test('novo envio entra como pendente e pode ser moderado', () async {
    const entity = CulturalEntity(
      id: '',
      name: 'Novo Coletivo de Teste',
      description: 'Coletivo de teste',
      status: ContentStatus.pending,
      createdBy: 'demo-colaborador',
    );
    final saved = await repository.saveEntity(entity);
    expect(saved.id, isNotEmpty);
    final pending = await repository.fetchEntities(includePending: true);
    expect(pending.any((item) => item.id == saved.id), isTrue);
    expect(
      pending.firstWhere((item) => item.id == saved.id).status,
      ContentStatus.pending,
    );
    await repository.updateContentStatus(
      type: ContentType.entity,
      id: saved.id,
      status: ContentStatus.approved,
      moderatorId: 'demo-admin',
      reason: 'Dados conferidos',
    );
    final publicItems = await repository.fetchEntities();
    expect(publicItems.any((item) => item.id == saved.id), isTrue);
  });

  test('projeto e midia podem ser criados no modo demo', () async {
    const project = CulturalProject(
      id: '',
      title: 'Projeto de Teste',
      description: 'Descricao',
      status: ContentStatus.pending,
    );
    final savedProject = await repository.saveProject(project);
    expect(savedProject.id, isNotEmpty);
    const media = MediaItem(
      id: '',
      title: 'Registro de Teste',
      description: 'Registro',
      status: ContentStatus.pending,
    );
    final savedMedia = await repository.saveMedia(media);
    expect(savedMedia.id, isNotEmpty);
  });
}
