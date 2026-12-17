import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/catalog_entry.dart';
import '../../../models/media_item.dart';
import '../../../providers/catalog_provider.dart';
import '../../navigation/open_entry.dart';
import '../../widgets/app_states.dart';
import '../../widgets/category_icon.dart';
import '../../widgets/content_card.dart';
import '../../widgets/detail_hero_carousel.dart';
import '../../widgets/detail_season_section.dart';
import '../../widgets/image_credit_line.dart';
import '../../widgets/section_header.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final category = catalog.categoryById(categoryId);
    if (catalog.loading && category == null) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (category == null) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(title: const Text('Area cultural')),
        body: const AppEmptyState(
          icon: Icons.category_outlined,
          title: 'Area nao encontrada',
          message: 'Ela pode ter sido desativada pelo administrador.',
        ),
      );
    }

    final media = catalog.media
        .where((item) => item.categoryId == categoryId)
        .toList();
    final projects = catalog.projects
        .where((item) => item.categoryId == categoryId)
        .toList();
    final entities = catalog.entities
        .where((item) => item.categoryId == categoryId)
        .toList();
    final artists = catalog.artists
        .where((item) => item.categoryId == categoryId)
        .toList();
    final spaces = catalog.spaces
        .where((item) => item.categoryId == categoryId)
        .toList();
    final events = catalog.eventsForCategory(categoryId);
    final images = <String>[
      if (category.coverUrl != null) category.coverUrl!,
      for (final item in media)
        if (!item.isPlayable) item.thumbnailEfetiva ?? '',
      for (final item in artists) item.photoUrl ?? '',
      for (final item in spaces) item.imageUrl ?? '',
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.brandBlueDeep,
            foregroundColor: Colors.white,
            leading: IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            title: Text(category.name, maxLines: 1),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: DetailHeroCarousel(
                images: images,
                badge: 'Area cultural',
                fallbackIcon: CategoryIcon.iconFor(category.icon),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: AppColors.brandGradient,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: CategoryIcon(iconKey: category.icon, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              category.name,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    height: 1.15,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _summary(
                                media.length,
                                entities.length,
                                artists.length,
                                projects.length,
                              ),
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: AppColors.hint),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (category.description.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      category.description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.secondaryText,
                        height: 1.55,
                      ),
                    ),
                  ],
                  ImageCreditLine(
                    credit: category.coverCredit,
                    sourceUrl: category.coverSourceUrl,
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: () =>
                        context.push('/contribuir?category=$categoryId'),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Contribuir nesta area'),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: DetailSeasonSection(
              events: events,
              media: media,
              title: 'Temporadas e eventos',
              subtitle:
                  'Assista aos eventos desta area como episodios de uma serie',
              emptyMessage:
                  'Ainda nao ha videos publicados nesta area. Se voce tem um '
                  'registro em video, envie para o acervo.',
            ),
          ),
          if (media.isNotEmpty) _mediaRail('Acervo da area', media),
          if (entities.isNotEmpty)
            _entryRail(
              'Entidades e coletivos',
              entities.map(CatalogEntry.fromEntity).toList(),
            ),
          if (projects.isNotEmpty)
            _entryRail(
              'Projetos e iniciativas',
              projects.map(CatalogEntry.fromProject).toList(),
            ),
          if (artists.isNotEmpty)
            _entryRail(
              'Artistas e agentes',
              artists.map(CatalogEntry.fromArtist).toList(),
            ),
          if (spaces.isNotEmpty)
            _entryRail(
              'Espacos culturais',
              spaces.map(CatalogEntry.fromSpace).toList(),
            ),
          if (media.isEmpty &&
              entities.isEmpty &&
              projects.isEmpty &&
              artists.isEmpty &&
              spaces.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: 40),
                child: AppEmptyState(
                  icon: Icons.spa_outlined,
                  title: 'Area em construcao',
                  message:
                      'Ainda não há conteúdos publicados nesta área. Contribua com o acervo.',
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  String _summary(int media, int entities, int artists, int projects) {
    return '$media registros • $entities entidades • '
        '$artists artistas • $projects projetos';
  }

  Widget _mediaRail(String title, List<MediaItem> media) {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: title),
          SizedBox(
            height: 236,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: media.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final item = media[index];
                final entry = CatalogEntry.fromMedia(item);
                return ContentCard(
                  entry: entry,
                  onTap: () => openCatalogEntry(context, entry),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _entryRail(String title, List<CatalogEntry> entries) {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: title),
          SizedBox(
            height: 236,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: entries.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final entry = entries[index];
                return ContentCard(
                  entry: entry,
                  onTap: () => openCatalogEntry(context, entry),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
