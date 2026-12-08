import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/artist.dart';
import '../../../models/catalog_entry.dart';
import '../../../models/cultural_entity.dart';
import '../../../models/cultural_event.dart';
import '../../../models/enums.dart';
import '../../../models/media_item.dart';
import '../../../providers/admin_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/catalog_provider.dart';
import '../../../providers/submission_provider.dart';
import '../../navigation/open_entry.dart';
import '../../widgets/app_states.dart';
import '../../widgets/content_card.dart';
import '../../widgets/detail_hero_carousel.dart';
import '../../widgets/detail_season_section.dart';
import '../../widgets/image_credit_line.dart';
import '../../widgets/report_dialog.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_chip.dart';

class EntityDetailScreen extends StatelessWidget {
  const EntityDetailScreen({super.key, required this.entityId});

  final String entityId;

  CulturalEntity? _find(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final direct = catalog.entityById(entityId);
    if (direct != null) return direct;
    final submissions = context.watch<SubmissionProvider>();
    for (final item in submissions.entities) {
      if (item.id == entityId) return item;
    }
    final admin = context.watch<AdminProvider>();
    for (final item in admin.entities) {
      if (item.id == entityId) return item;
    }
    return null;
  }

  Future<void> _launch(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir este link.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final entity = _find(context);
    if (entity == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('Entidade')),
        body: const AppEmptyState(
          icon: Icons.groups_outlined,
          title: 'Entidade nao encontrada',
          message: 'Ela pode ter sido removida ou ainda não foi aprovada.',
        ),
      );
    }
    final catalog = context.watch<CatalogProvider>();
    final auth = context.watch<AuthProvider>();
    final canEdit =
        auth.canModerate ||
        (auth.canContribute && auth.profile?.id == entity.createdBy);
    final projects = catalog.projects
        .where((item) => item.entityId == entity.id)
        .toList();
    final directMedia = catalog.media
        .where((item) => item.entityId == entity.id)
        .toList();
    final projectIds = projects.map((item) => item.id).toSet();
    final projectMedia = catalog.media
        .where((item) => projectIds.contains(item.projectId))
        .toList();
    final related = <MediaItem>[
      ...directMedia,
      ...projectMedia.where((item) => !directMedia.any((m) => m.id == item.id)),
    ];
    final fallback = entity.categoryId == null
        ? <MediaItem>[]
        : catalog.media
              .where((item) => item.categoryId == entity.categoryId)
              .take(8)
              .toList();
    final showcase = related.isNotEmpty ? related : fallback;
    final visual = showcase.where((item) => !item.isPlayable).toList();
    final events = <CulturalEvent>[
      ...catalog.eventsForEntity(entity.id),
      for (final project in projects)
        ...catalog
            .eventsForProject(project.id)
            .where((event) => event.entityId != entity.id),
    ];
    if (events.isEmpty) {
      events.addAll(catalog.eventsForCategory(entity.categoryId));
    }
    final artistIds = related
        .map((item) => item.artistId)
        .whereType<String>()
        .toSet();
    final artists = catalog.artists
        .where((item) => artistIds.contains(item.id))
        .toList();
    final images = <String>[
      if (entity.coverUrl != null) entity.coverUrl!,
      if (entity.logoUrl != null) entity.logoUrl!,
      for (final item in visual) item.thumbnailEfetiva ?? '',
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.brandBlueDeep,
            foregroundColor: Colors.white,
            actions: [
              if (canEdit)
                IconButton(
                  onPressed: () => context.push(
                    auth.canModerate
                        ? '/admin/entidade'
                        : '/contribuir/entidade',
                    extra: entity,
                  ),
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Editar entidade',
                ),
              PopupMenuButton<String>(
                onSelected: (_) => showContentReport(
                  context,
                  contentType: ContentType.entity,
                  contentId: entity.id,
                ),
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'report',
                    child: Text('Denunciar conteudo'),
                  ),
                ],
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: DetailHeroCarousel(
                images: images,
                badge: 'Entidade',
                fallbackIcon: Icons.groups_outlined,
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
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.outline),
                          color: AppColors.surface,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: const Icon(
                          Icons.groups_rounded,
                          color: AppColors.brandGreenLight,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entity.name,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    height: 1.15,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                if (entity.categoryName != null)
                                  StatusChip(
                                    label: entity.categoryName!,
                                    color: AppColors.brandBlue,
                                  ),
                                if (entity.status != ContentStatus.approved)
                                  StatusChip(
                                    label: entity.status.label,
                                    color: AppColors.warning,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (entity.description.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      entity.description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        height: 1.6,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                  ImageCreditLine(
                    credit: entity.imageCredit,
                    sourceUrl: entity.imageSourceUrl,
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (entity.contact != null)
                        _Action(
                          icon: Icons.chat_bubble_outline_rounded,
                          label: 'Contato',
                          onTap: () => _launch(
                            context,
                            entity.contact!.contains('@')
                                ? 'mailto:${entity.contact}'
                                : 'https://wa.me/${entity.contact!.replaceAll(RegExp(r'[^0-9]'), '')}',
                          ),
                        ),
                      if (entity.instagramUrl != null)
                        _Action(
                          icon: Icons.camera_alt_outlined,
                          label: 'Instagram',
                          onTap: () => _launch(context, entity.instagramUrl!),
                        ),
                      if (entity.youtubeUrl != null)
                        _Action(
                          icon: Icons.play_circle_outline_rounded,
                          label: 'Canal no YouTube',
                          onTap: () => _launch(context, entity.youtubeUrl!),
                        ),
                      if (entity.hasLocation)
                        _Action(
                          icon: Icons.map_outlined,
                          label: 'Mapa',
                          onTap: () => _launch(
                            context,
                            'https://www.openstreetmap.org/?mlat=${entity.latitude}&mlon=${entity.longitude}#map=16/${entity.latitude}/${entity.longitude}',
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.place_outlined,
                        size: 14,
                        color: AppColors.hint,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          entity.locationLabel,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: AppColors.hint),
                        ),
                      ),
                    ],
                  ),
                  if (entity.history.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.outline),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.history_edu_rounded,
                                size: 18,
                                color: AppColors.brandGreenLight,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Historia e memoria',
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w900),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            entity.history,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppColors.secondaryText,
                                  height: 1.65,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: DetailSeasonSection(
              events: events,
              media: related,
              title: 'Temporadas desta entidade',
              subtitle:
                  'Eventos e registros do coletivo organizados em episodios',
              emptyMessage:
                  'Ainda nao ha videos publicados desta entidade. '
                  'Envie um registro para o acervo.',
            ),
          ),
          if (projects.isNotEmpty)
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'Projetos da entidade'),
                  SizedBox(
                    height: 236,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: projects.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final entry = CatalogEntry.fromProject(projects[index]);
                        return ContentCard(
                          entry: entry,
                          onTap: () => openCatalogEntry(context, entry),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          if (visual.isNotEmpty) _mediaRail('Registros visuais', visual),
          if (artists.isNotEmpty) _artistRail(context, artists),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
              child: OutlinedButton.icon(
                onPressed: () => context.push(
                  '/contribuir?entity=${entity.id}&category=${entity.categoryId ?? ''}',
                ),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Enviar conteudo para esta entidade'),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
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
                final entry = CatalogEntry.fromMedia(media[index]);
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

  Widget _artistRail(BuildContext context, List<CulturalArtist> artists) {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Artistas ligados ao coletivo'),
          SizedBox(
            height: 236,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: artists.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final entry = CatalogEntry.fromArtist(artists[index]);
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

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 16, color: AppColors.brandGreenLight),
      label: Text(label),
      onPressed: onTap,
    );
  }
}
