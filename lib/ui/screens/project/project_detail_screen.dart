import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/catalog_entry.dart';
import '../../../models/cultural_project.dart';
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

class ProjectDetailScreen extends StatelessWidget {
  const ProjectDetailScreen({super.key, required this.projectId});

  final String projectId;

  CulturalProject? _find(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final direct = catalog.projectById(projectId);
    if (direct != null) return direct;
    final submissions = context.watch<SubmissionProvider>();
    for (final item in submissions.projects) {
      if (item.id == projectId) return item;
    }
    final admin = context.watch<AdminProvider>();
    for (final item in admin.projects) {
      if (item.id == projectId) return item;
    }
    return null;
  }

  Future<void> _openMap(BuildContext context) async {
    final project = _find(context);
    if (project == null || !project.hasLocation) return;
    final uri = Uri.parse(
      'https://www.openstreetmap.org/?mlat=${project.latitude}&mlon=${project.longitude}#map=16/${project.latitude}/${project.longitude}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final project = _find(context);
    if (project == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('Projeto')),
        body: const AppEmptyState(
          icon: Icons.folder_outlined,
          title: 'Projeto nao encontrado',
          message: 'Ele pode ter sido removido ou ainda não foi aprovado.',
        ),
      );
    }
    final catalog = context.watch<CatalogProvider>();
    final auth = context.watch<AuthProvider>();
    final canEdit =
        auth.canModerate ||
        (auth.canContribute && auth.profile?.id == project.createdBy);
    final directMedia = catalog.media
        .where((item) => item.projectId == project.id)
        .toList();
    final fallback = project.categoryId == null
        ? <MediaItem>[]
        : catalog.media
              .where((item) => item.categoryId == project.categoryId)
              .take(8)
              .toList();
    final related = directMedia.isNotEmpty ? directMedia : fallback;
    final visual = related.where((item) => !item.isPlayable).toList();
    final events = directMedia.isNotEmpty
        ? catalog.eventsForProject(project.id)
        : catalog.eventsForCategory(project.categoryId);
    final entity = project.entityId == null
        ? null
        : catalog.entityById(project.entityId!);
    final images = <String>[
      if (project.coverUrl != null) project.coverUrl!,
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
                    auth.canModerate ? '/admin/projeto' : '/contribuir/projeto',
                    extra: project,
                  ),
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Editar projeto',
                ),
              PopupMenuButton<String>(
                onSelected: (_) => showContentReport(
                  context,
                  contentType: ContentType.project,
                  contentId: project.id,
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
                badge: 'Projeto',
                fallbackIcon: Icons.folder_outlined,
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
                    project.title,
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
                      if (project.categoryName != null)
                        StatusChip(
                          label: project.categoryName!,
                          color: AppColors.brandBlue,
                        ),
                      if (project.status != ContentStatus.approved)
                        StatusChip(
                          label: project.status.label,
                          color: AppColors.warning,
                        ),
                    ],
                  ),
                  if (entity != null) ...[
                    const SizedBox(height: 10),
                    InkWell(
                      onTap: () => context.push('/entidade/${entity.id}'),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.groups_rounded,
                            size: 14,
                            color: AppColors.brandGreenLight,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            entity.name,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: AppColors.brandGreenLight,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 14,
                            color: AppColors.brandGreenLight,
                          ),
                        ],
                      ),
                    ),
                  ],
                  ImageCreditLine(
                    credit: project.imageCredit,
                    sourceUrl: project.imageSourceUrl,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_month_outlined,
                        size: 15,
                        color: AppColors.hint,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        project.periodLabel,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                  if (project.location != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.place_outlined,
                          size: 15,
                          color: AppColors.hint,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            project.location!,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: AppColors.secondaryText),
                          ),
                        ),
                        if (project.hasLocation)
                          TextButton(
                            onPressed: () => _openMap(context),
                            child: const Text('Ver mapa'),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (project.description.isNotEmpty)
                    _InfoCard(
                      icon: Icons.format_quote_rounded,
                      title: 'Sobre o projeto',
                      body: project.description,
                    ),
                  if (project.objectives.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _InfoCard(
                      icon: Icons.flag_outlined,
                      title: 'Objetivos',
                      body: project.objectives,
                    ),
                  ],
                  if (project.collaborators.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Colaboradores',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final collaborator in project.collaborators)
                          Chip(label: Text(collaborator)),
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
              title: 'Temporadas deste projeto',
              subtitle:
                  'Encontros, apresentacoes e acoes do projeto em episodios',
              emptyMessage:
                  'Ainda nao ha videos publicados deste projeto. '
                  'Envie um registro para o acervo.',
            ),
          ),
          if (visual.isNotEmpty) _mediaRail('Registros visuais', visual),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
              child: OutlinedButton.icon(
                onPressed: () => context.push(
                  '/contribuir/midia?project=${project.id}&entity=${project.entityId ?? ''}&category=${project.categoryId ?? ''}',
                ),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Enviar registro deste projeto'),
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
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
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
              Icon(icon, size: 18, color: AppColors.brandGreenLight),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              height: 1.65,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
