import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/artist.dart';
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
import '../../widgets/image_credit_line.dart';
import '../../widgets/report_dialog.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_chip.dart';

class ArtistDetailScreen extends StatelessWidget {
  const ArtistDetailScreen({super.key, required this.artistId});

  final String artistId;

  CulturalArtist? _find(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final direct = catalog.artistById(artistId);
    if (direct != null) return direct;
    final submissions = context.watch<SubmissionProvider>();
    for (final item in submissions.artists) {
      if (item.id == artistId) return item;
    }
    final admin = context.watch<AdminProvider>();
    for (final item in admin.artists) {
      if (item.id == artistId) return item;
    }
    return null;
  }

  void _launch(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final artist = _find(context);
    if (artist == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('Artista')),
        body: const AppEmptyState(
          icon: Icons.person_outline_rounded,
          title: 'Artista nao encontrado',
          message: 'Ele pode ter sido removido ou ainda não foi aprovado.',
        ),
      );
    }
    final catalog = context.watch<CatalogProvider>();
    final auth = context.watch<AuthProvider>();
    final canEdit =
        auth.canModerate ||
        (auth.canContribute && auth.profile?.id == artist.createdBy);
    final directMedia = catalog.media
        .where((item) => item.artistId == artist.id)
        .toList();
    final fallbackMedia = artist.categoryId == null
        ? <MediaItem>[]
        : catalog.media
              .where((item) => item.categoryId == artist.categoryId)
              .toList();
    final related = directMedia.isNotEmpty
        ? directMedia
        : fallbackMedia.take(8).toList();
    final visual = related.where((item) => !item.isPlayable).toList();
    final eventIds = related
        .map((item) => item.eventId)
        .whereType<String>()
        .toSet();
    final events = <CulturalEvent>[];
    for (final id in eventIds) {
      final event = catalog.eventById(id);
      if (event != null) events.add(event);
    }
    if (events.isEmpty) {
      events.addAll(catalog.eventsForCategory(artist.categoryId));
    }
    final otherArtists = catalog.artists
        .where(
          (item) =>
              item.id != artist.id && item.categoryId == artist.categoryId,
        )
        .take(10)
        .toList();
    final images = <String>[
      if (artist.photoUrl != null) artist.photoUrl!,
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
                    auth.canModerate ? '/admin/artista' : '/contribuir/artista',
                    extra: artist,
                  ),
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Editar artista',
                ),
              PopupMenuButton<String>(
                onSelected: (_) => showContentReport(
                  context,
                  contentType: ContentType.artist,
                  contentId: artist.id,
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
                badge: 'Artista',
                fallbackIcon: Icons.person_outline_rounded,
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
                    artist.displayName,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      height: 1.15,
                    ),
                  ),
                  if (artist.artisticName != null &&
                      artist.name != artist.artisticName) ...[
                    const SizedBox(height: 2),
                    Text(
                      artist.name,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      if (artist.categoryName != null)
                        StatusChip(
                          label: artist.categoryName!,
                          color: AppColors.brandBlue,
                        ),
                      if (artist.status != ContentStatus.approved)
                        StatusChip(
                          label: artist.status.label,
                          color: AppColors.warning,
                        ),
                    ],
                  ),
                  if (artist.biography.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.outline),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sobre o artista',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            artist.biography,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppColors.secondaryText,
                                  height: 1.6,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  ImageCreditLine(
                    credit: artist.imageCredit,
                    sourceUrl: artist.imageSourceUrl,
                  ),
                  if (artist.contact != null ||
                      artist.instagramUrl != null) ...[
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (artist.contact != null)
                          ActionChip(
                            avatar: const Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 16,
                            ),
                            label: const Text('Contato'),
                            onPressed: () => _launch(
                              artist.contact!.contains('@')
                                  ? 'mailto:${artist.contact}'
                                  : artist.contact!,
                            ),
                          ),
                        if (artist.instagramUrl != null)
                          ActionChip(
                            avatar: const Icon(
                              Icons.camera_alt_outlined,
                              size: 16,
                            ),
                            label: const Text('Instagram'),
                            onPressed: () => _launch(artist.instagramUrl!),
                          ),
                      ],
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
              title: 'Temporadas de ${artist.displayName}',
              subtitle: directMedia.isNotEmpty
                  ? 'Eventos e apresentacoes deste artista em episodios'
                  : 'Temporadas da area cultural deste artista',
              emptyMessage:
                  'Ainda nao ha videos publicados com este artista. '
                  'Se voce tem um registro, envie para o acervo.',
            ),
          ),
          if (visual.isNotEmpty) _mediaRail('Registros visuais', visual),
          if (otherArtists.isNotEmpty)
            _artistRail(context, 'Outros artistas da area', otherArtists),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
              child: OutlinedButton.icon(
                onPressed: () => context.push(
                  '/contribuir/midia?category=${artist.categoryId ?? ''}',
                ),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Enviar registro deste artista'),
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

  Widget _artistRail(
    BuildContext context,
    String title,
    List<CulturalArtist> artists,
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
