import 'package:flutter_test/flutter_test.dart';

import 'package:barreiras_cultura/models/catalog_entry.dart';
import 'package:barreiras_cultura/models/enums.dart';
import 'package:barreiras_cultura/models/home_banner.dart';
import 'package:barreiras_cultura/models/media_item.dart';
import 'package:barreiras_cultura/models/profile.dart';

void main() {
  group('MediaItem', () {
    test('faz parsing do contrato do Supabase', () {
      final item = MediaItem.fromJson({
        'id': 'm1',
        'title': 'Roda de capoeira',
        'kind': 'video',
        'youtube_video_id': 'M7lc1UVf-VE',
        'status': 'approved',
        'featured': true,
        'display_order': 3,
        'tags': ['capoeira', 'roda'],
        'categories': {'name': 'Capoeira e Cultura Popular'},
        'entities': {'name': 'Raizes do Oeste'},
      });
      expect(item.title, 'Roda de capoeira');
      expect(item.categoryName, 'Capoeira e Cultura Popular');
      expect(item.entityName, 'Raizes do Oeste');
      expect(item.isPlayable, isTrue);
      expect(item.featured, isTrue);
      expect(item.tags, contains('roda'));
      expect(item.thumbnailEfetiva, contains('M7lc1UVf-VE'));
    });

    test('nao marca video invalido como reproduzivel', () {
      const item = MediaItem(
        id: 'm2',
        title: 'Video invalido',
        youtubeVideoId: 'abc',
      );
      expect(item.isPlayable, isFalse);
    });
  });

  group('CatalogEntry', () {
    test('converte midia em entrada de catalogo', () {
      const item = MediaItem(
        id: 'm1',
        title: 'Entrevista',
        kind: MediaKind.interview,
        youtubeVideoId: 'M7lc1UVf-VE',
        status: ContentStatus.approved,
      );
      final entry = CatalogEntry.fromMedia(item);
      expect(entry.playable, isTrue);
      expect(entry.type, ContentType.media);
      expect(entry.badge, 'Entrevista');
    });
  });

  group('Perfil', () {
    test('reconhece papeis e permissoes', () {
      const admin = UserProfile(
        id: '1',
        fullName: 'Admin',
        email: 'a@a.com',
        role: UserRole.admin,
      );
      const contributor = UserProfile(
        id: '2',
        fullName: 'Colaborador',
        email: 'c@c.com',
        role: UserRole.contributor,
      );
      expect(admin.canModerate, isTrue);
      expect(admin.isAdmin, isTrue);
      expect(contributor.canModerate, isFalse);
      expect(contributor.canContribute, isTrue);
    });
  });

  group('HomeBanner', () {
    test('gera rota para categoria e projeto', () {
      const categoryBanner = HomeBanner(
        id: 'b1',
        title: 'Capoeira',
        imageUrl: 'assets/demo/hero_capoeira.png',
        targetType: 'category',
        targetId: 'cat-capoeira',
      );
      const projectBanner = HomeBanner(
        id: 'b2',
        title: 'FLIB',
        imageUrl: 'assets/demo/hero_literatura.png',
        targetType: 'project',
        targetId: 'proj-1',
      );
      const routeBanner = HomeBanner(
        id: 'b3',
        title: 'Espacos',
        imageUrl: 'assets/demo/hero_memoria.png',
        targetType: 'route',
        route: '/espacos',
      );
      expect(categoryBanner.effectiveRoute, '/categoria/cat-capoeira');
      expect(projectBanner.effectiveRoute, '/projeto/proj-1');
      expect(routeBanner.effectiveRoute, '/espacos');
    });
  });
}
