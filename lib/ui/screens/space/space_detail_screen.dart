import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/catalog_entry.dart';
import '../../../models/cultural_space.dart';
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

class SpaceDetailScreen extends StatelessWidget {
  const SpaceDetailScreen({super.key, required this.spaceId});

  final String spaceId;

  CulturalSpace? _find(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final direct = catalog.spaceById(spaceId);
    if (direct != null) return direct;
    final submissions = context.watch<SubmissionProvider>();
    for (final item in submissions.spaces) {
      if (item.id == spaceId) return item;
    }
    final admin = context.watch<AdminProvider>();
    for (final item in admin.spaces) {
      if (item.id == spaceId) return item;
    }
    return null;
  }

  Future<void> _openMap(BuildContext context, CulturalSpace space) async {
    if (!space.hasLocation) return;
    final uri = Uri.parse(
      'https://www.openstreetmap.org/?mlat=${space.latitude}&mlon=${space.longitude}#map=16/${space.latitude}/${space.longitude}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _contact(BuildContext context, String contact) async {
    final uri = Uri.tryParse(
      contact.contains('@')
          ? 'mailto:$contact'
          : 'https://wa.me/${contact.replaceAll(RegExp(r'[^0-9]'), '')}',
    );
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final space = _find(context);
    if (space == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('Espaco cultural')),
        body: const AppEmptyState(
          icon: Icons.location_city_outlined,
          title: 'Espaco nao encontrado',
          message: 'Ele pode ter sido removido ou ainda não foi aprovado.',
        ),
      );
    }
    final catalog = context.watch<CatalogProvider>();
    final auth = context.watch<AuthProvider>();
    final canEdit =
        auth.canModerate ||
        (auth.canContribute && auth.profile?.id == space.createdBy);
    final media = space.categoryId == null
        ? <MediaItem>[]
        : catalog.media
              .where((item) => item.categoryId == space.categoryId)
              .take(12)
              .toList();
    final visual = media.where((item) => !item.isPlayable).toList();
    final events = catalog.eventsForCategory(space.categoryId);
    final category = catalog.categoryById(space.categoryId);
    final relatedSpaces = catalog.spaces
        .where(
          (item) => item.id != space.id && item.categoryId == space.categoryId,
        )
        .take(10)
        .toList();
    final images = <String>[
      if (space.imageUrl != null) space.imageUrl!,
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
                    auth.canModerate ? '/admin/espaco' : '/contribuir/espaco',
                    extra: space,
                  ),
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Editar espaco',
                ),
              PopupMenuButton<String>(
                onSelected: (_) => showContentReport(
                  context,
                  contentType: ContentType.space,
                  contentId: space.id,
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
                badge: 'Espaco cultural',
                fallbackIcon: Icons.location_city_outlined,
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
                    space.name,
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
                      if (space.categoryName != null)
                        StatusChip(
                          label: space.categoryName!,
                          color: AppColors.brandBlue,
                        ),
                      if (space.status != ContentStatus.approved)
                        StatusChip(
                          label: space.status.label,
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
                          space.locationLabel,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(color: AppColors.secondaryText),
                        ),
                      ),
                      if (space.hasLocation)
                        TextButton(
                          onPressed: () => _openMap(context, space),
                          child: const Text('Abrir mapa'),
                        ),
                    ],
                  ),
                  if (space.description.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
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
                                Icons.info_outline_rounded,
                                size: 18,
                                color: AppColors.brandGreenLight,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Sobre este espaco',
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w900),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            space.description,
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
                    credit: space.imageCredit,
                    sourceUrl: space.imageSourceUrl,
                  ),
                  if (space.contact != null) ...[
                    const SizedBox(height: 14),
                    ActionChip(
                      avatar: const Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 16,
                      ),
                      label: Text(space.contact!),
                      onPressed: () => _contact(context, space.contact!),
                    ),
                  ],
                  if (space.hasLocation) ...[
                    const SizedBox(height: 16),
                    _MapCard(
                      space: space,
                      onTap: () => _openMap(context, space),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: DetailSeasonSection(
              events: events,
              media: media,
              title: 'Vivencias neste espaco',
              subtitle: category == null
                  ? 'Temporadas e registros da area cultural'
                  : 'Eventos e temporadas de ${category.name}',
              emptyMessage:
                  'Ainda nao ha videos publicados ligados a este espaco. '
                  'Envie um registro para o acervo.',
            ),
          ),
          if (visual.isNotEmpty) _mediaRail('Registros visuais', visual),
          if (relatedSpaces.isNotEmpty)
            _spaceRail(context, 'Outros espacos da area', relatedSpaces),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
              child: OutlinedButton.icon(
                onPressed: () => context.push(
                  '/contribuir/midia?category=${space.categoryId ?? ''}',
                ),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Enviar registro deste espaco'),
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

  Widget _spaceRail(
    BuildContext context,
    String title,
    List<CulturalSpace> spaces,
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
              itemCount: spaces.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final entry = CatalogEntry.fromSpace(spaces[index]);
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

class _MapCard extends StatelessWidget {
  const _MapCard({required this.space, required this.onTap});

  final CulturalSpace space;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outline),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: AppColors.brandGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.map_outlined,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Como chegar',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Localizacao: ${space.latitude!.toStringAsFixed(5)}, '
                    '${space.longitude!.toStringAsFixed(5)}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.hint),
          ],
        ),
      ),
    );
  }
}
