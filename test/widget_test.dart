import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:barreiras_cultura/models/catalog_entry.dart';
import 'package:barreiras_cultura/models/enums.dart';
import 'package:barreiras_cultura/ui/widgets/content_card.dart';
import 'package:barreiras_cultura/ui/widgets/detail_hero_carousel.dart';
import 'package:barreiras_cultura/ui/widgets/detail_season_section.dart';
import 'package:barreiras_cultura/ui/widgets/detail_video_section.dart';
import 'package:barreiras_cultura/ui/widgets/status_chip.dart';

void main() {
  testWidgets('ContentCard exibe titulo e badge', (tester) async {
    const entry = CatalogEntry(
      type: ContentType.media,
      id: 'midia-teste',
      title: 'Memoria do rio Grande',
      subtitle: 'Instituto Memoria do Oeste',
      badge: 'Entrevista',
      playable: true,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ContentCard(entry: entry, onTap: () {}),
        ),
      ),
    );
    expect(find.text('Memoria do rio Grande'), findsOneWidget);
    expect(find.text('ENTREVISTA'), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
  });

  testWidgets('StatusChip mostra o status', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: StatusChip(label: 'PUBLICADO', color: Colors.green),
        ),
      ),
    );
    expect(find.text('PUBLICADO'), findsOneWidget);
  });

  testWidgets('DetailHeroCarousel mostra fallback sem imagens', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DetailHeroCarousel(
            images: [],
            fallbackIcon: Icons.groups_outlined,
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.groups_outlined), findsOneWidget);
  });

  testWidgets('DetailSeasonSection mostra aviso sem temporadas', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DetailSeasonSection(
            events: [],
            media: [],
            emptyMessage: 'Ainda nao ha temporadas publicadas.',
          ),
        ),
      ),
    );
    expect(find.text('Ainda nao ha temporadas publicadas.'), findsOneWidget);
  });

  testWidgets('DetailVideoSection mostra aviso sem videos', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DetailVideoSection(
            videos: [],
            emptyMessage: 'Ainda nao ha videos publicados.',
          ),
        ),
      ),
    );
    expect(find.text('Ainda nao ha videos publicados.'), findsOneWidget);
  });
}
