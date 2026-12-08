import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/catalog_entry.dart';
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
import '../../widgets/event_map_preview.dart';
import '../../widgets/image_credit_line.dart';
import '../../widgets/report_dialog.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_chip.dart';

class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({super.key, required this.eventId});

  final String eventId;

  CulturalEvent? _find(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final direct = catalog.eventById(eventId);
    if (direct != null) return direct;
    final submissions = context.watch<SubmissionProvider>();
    for (final item in submissions.events) {
      if (item.id == eventId) return item;
    }
    final admin = context.watch<AdminProvider>();
    for (final item in admin.events) {
      if (item.id == eventId) return item;
    }
    return null;
  }

  Future<void> _openMap(BuildContext context, CulturalEvent event) async {
    if (!event.hasLocation) return;
    final uri = Uri.parse(
      'https://www.openstreetmap.org/?mlat=${event.latitude}&mlon=${event.longitude}#map=16/${event.latitude}/${event.longitude}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final event = _find(context);
    if (event == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('Evento')),
        body: const AppEmptyState(
          icon: Icons.event_outlined,
          title: 'Evento nao encontrado',
          message: 'Ele pode ter sido removido ou ainda não foi aprovado.',
        ),
      );
    }
    final catalog = context.watch<CatalogProvider>();
    final auth = context.watch<AuthProvider>();
    final canEdit =
        auth.canModerate ||
        (auth.canContribute && auth.profile?.id == event.createdBy);
    final eventMedia = catalog.media
        .where((item) => item.eventId == event.id)
        .toList();
    final videos = eventMedia.where((item) => item.isPlayable).toList();
    final photos = eventMedia.where((item) => !item.isPlayable).toList();
    final images = <String>[
      if (event.coverUrl != null) event.coverUrl!,
      for (final item in photos) item.thumbnailEfetiva ?? '',
    ];
    final relatedEvents = catalog.events
        .where(
          (item) => item.id != event.id && item.categoryId == event.categoryId,
        )
        .take(10)
        .toList();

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
                    auth.canModerate ? '/admin/evento' : '/contribuir/evento',
                    extra: event,
                  ),
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Editar evento',
                ),
              PopupMenuButton<String>(
                onSelected: (_) => showContentReport(
                  context,
                  contentType: ContentType.event,
                  contentId: event.id,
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
                badge: 'Temporada',
                fallbackIcon: Icons.event_outlined,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      StatusChip(
                        label: event.periodLabel,
                        color: AppColors.brandBlue,
                      ),
                      if (event.categoryName != null)
                        StatusChip(
                          label: event.categoryName!,
                          color: AppColors.brandGreenLight,
                        ),
                      if (event.status != ContentStatus.approved)
                        StatusChip(
                          label: event.status.label,
                          color: AppColors.warning,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.place_outlined,
                        size: 16,
                        color: AppColors.hint,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          [
                            if (event.location != null) event.location!,
                            if (event.neighborhood != null) event.neighborhood!,
                          ].join(' - '),
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(color: AppColors.secondaryText),
                        ),
                      ),
                      if (event.hasLocation)
                        TextButton(
                          onPressed: () => _openMap(context, event),
                          child: const Text('Abrir mapa'),
                        ),
                    ],
                  ),
                  if (event.description.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      event.description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.secondaryText,
                        height: 1.6,
                      ),
                    ),
                  ],
                  if (event.hasLocation) ...[
                    const SizedBox(height: 16),
                    EventMapPreview(event: event),
                  ],
                  ImageCreditLine(
                    credit: event.imageCredit,
                    sourceUrl: event.imageSourceUrl,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (event.entityId != null)
                        ActionChip(
                          avatar: const Icon(Icons.groups_rounded, size: 15),
                          label: Text(event.entityName ?? 'Entidade'),
                          onPressed: () =>
                              context.push('/entidade/${event.entityId}'),
                        ),
                      if (event.projectId != null)
                        ActionChip(
                          avatar: const Icon(Icons.folder_outlined, size: 15),
                          label: Text(event.projectName ?? 'Projeto'),
                          onPressed: () =>
                              context.push('/projeto/${event.projectId}'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: DetailSeasonSection(
              events: [event],
              media: eventMedia,
              title: 'Episódios desta temporada',
              subtitle: '${videos.length} vídeos disponíveis para assistir',
              emptyMessage:
                  'Esta temporada ainda não tem vídeos publicados. '
                  'Envie um registro para o acervo.',
            ),
          ),
          if (photos.isNotEmpty) _mediaRail('Registros visuais', photos),
          if (relatedEvents.isNotEmpty)
            _eventRail(context, 'Outras temporadas desta área', relatedEvents),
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

  Widget _eventRail(
    BuildContext context,
    String title,
    List<CulturalEvent> events,
  ) {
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
              itemCount: events.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final entry = CatalogEntry.fromEvent(events[index]);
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
