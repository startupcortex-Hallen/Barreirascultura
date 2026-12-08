import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/helpers/format_helpers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/catalog_entry.dart';
import '../../../models/enums.dart';
import '../../../models/media_item.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/catalog_provider.dart';
import '../../navigation/open_entry.dart';
import '../../widgets/app_states.dart';
import '../../widgets/content_card.dart';
import '../../widgets/detail_hero_carousel.dart';
import '../../widgets/app_video_player.dart';
import '../../widgets/image_credit_line.dart';
import '../../widgets/report_dialog.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_chip.dart';

class MediaDetailScreen extends StatefulWidget {
  const MediaDetailScreen({super.key, required this.mediaId});

  final String mediaId;

  @override
  State<MediaDetailScreen> createState() => _MediaDetailScreenState();
}

class _MediaDetailScreenState extends State<MediaDetailScreen> {
  MediaItem? _media;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final catalog = context.read<CatalogProvider>();
    final media = await catalog.findMediaById(widget.mediaId);
    if (!mounted) return;
    setState(() {
      _media = media;
      _loading = false;
    });
  }

  Future<void> _toggleFavorite() async {
    final media = _media;
    if (media == null) return;
    final auth = context.read<AuthProvider>();
    if (!auth.isAuthenticated) {
      await context.push('/login');
      return;
    }
    await context.read<CatalogProvider>().toggleFavorite(media.id);
    if (mounted) {
      final favorite = context.read<CatalogProvider>().isFavorite(media.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            favorite ? 'Adicionado aos favoritos.' : 'Removido dos favoritos.',
          ),
        ),
      );
    }
  }

  Future<void> _openExternal(MediaItem media) async {
    final url = media.externalUrl;
    if (url == null || url.isEmpty) return;
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir o link externo.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final media = _media;
    if (media == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('Registro cultural')),
        body: const AppEmptyState(
          icon: Icons.video_library_outlined,
          title: 'Registro nao encontrado',
          message: 'Ele pode ter sido removido ou ainda não foi aprovado.',
        ),
      );
    }
    final catalog = context.watch<CatalogProvider>();
    final auth = context.watch<AuthProvider>();
    final canEdit =
        auth.canModerate ||
        (auth.canContribute && auth.profile?.id == media.createdBy);
    final favorite = catalog.isFavorite(media.id);
    final related = catalog.media
        .where(
          (item) =>
              item.id != media.id &&
              (item.categoryId == media.categoryId ||
                  item.entityId == media.entityId ||
                  item.projectId == media.projectId ||
                  item.artistId == media.artistId ||
                  (media.eventId != null && item.eventId == media.eventId)),
        )
        .take(12)
        .toList();
    final photoRelated = related
        .where((item) => !item.isPlayable && item.thumbnailEfetiva != null)
        .toList();
    final visualImages = <String>[
      if (media.thumbnailEfetiva != null) media.thumbnailEfetiva!,
      for (final item in photoRelated) item.thumbnailEfetiva ?? '',
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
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
            actions: [
              if (canEdit)
                IconButton(
                  onPressed: () => context.push(
                    auth.canModerate ? '/admin/midia' : '/contribuir/midia',
                    extra: media,
                  ),
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Editar registro',
                ),
              IconButton(
                onPressed: _toggleFavorite,
                icon: Icon(
                  favorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: Colors.white,
                ),
                tooltip: 'Favoritar',
              ),
              PopupMenuButton<String>(
                onSelected: (_) => showContentReport(
                  context,
                  contentType: ContentType.media,
                  contentId: media.id,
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
              child: media.isPlayable
                  ? AppVideoPlayer(
                      key: ValueKey(media.id),
                      videoId: media.youtubeVideoId!,
                      mediaId: media.id,
                    )
                  : DetailHeroCarousel(
                      images: visualImages,
                      badge: media.kind.label,
                      fallbackIcon: Icons.photo_outlined,
                      aspectRatio: 16 / 10,
                    ),
            ),
          ),
          if (!media.isPlayable && media.externalUrl != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: OutlinedButton.icon(
                  onPressed: () => _openExternal(media),
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: const Text('Abrir registro original'),
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      StatusChip(
                        label: media.kind.label,
                        color: AppColors.brandBlue,
                      ),
                      if (media.categoryName != null)
                        StatusChip(
                          label: media.categoryName!,
                          color: AppColors.brandGreenLight,
                        ),
                      if (media.status != ContentStatus.approved)
                        StatusChip(
                          label: media.status.label,
                          color: AppColors.warning,
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    media.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      if (media.author != null)
                        _meta(Icons.person_outline_rounded, media.author!),
                      if (media.recordedAt != null)
                        _meta(
                          Icons.calendar_month_outlined,
                          formatarDataStreaming(media.recordedAt),
                        ),
                      if (media.durationLabel.isNotEmpty)
                        _meta(Icons.schedule_rounded, media.durationLabel),
                    ],
                  ),
                  ImageCreditLine(
                    credit: media.imageCredit,
                    sourceUrl: media.imageSourceUrl,
                  ),
                  if (media.description.isNotEmpty) ...[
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
                                Icons.menu_book_outlined,
                                size: 18,
                                color: AppColors.brandGreenLight,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Sobre este registro',
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w900),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            media.description,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppColors.secondaryText,
                                  height: 1.65,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (media.entityId != null ||
                      media.projectId != null ||
                      media.eventId != null) ...[
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (media.eventId != null)
                          ActionChip(
                            avatar: const Icon(Icons.event_outlined, size: 15),
                            label: Text(media.eventName ?? 'Temporada'),
                            onPressed: () =>
                                context.push('/evento/${media.eventId}'),
                          ),
                        if (media.entityId != null)
                          ActionChip(
                            avatar: const Icon(Icons.groups_rounded, size: 15),
                            label: Text(media.entityName ?? 'Entidade'),
                            onPressed: () =>
                                context.push('/entidade/${media.entityId}'),
                          ),
                        if (media.projectId != null)
                          ActionChip(
                            avatar: const Icon(Icons.folder_outlined, size: 15),
                            label: Text(media.projectName ?? 'Projeto'),
                            onPressed: () =>
                                context.push('/projeto/${media.projectId}'),
                          ),
                      ],
                    ),
                  ],
                  if (media.tags.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final tag in media.tags)
                          Chip(
                            label: Text('#$tag'),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                  ],
                  if (media.status != ContentStatus.approved) ...[
                    const SizedBox(height: 14),
                    _StatusNotice(status: media.status),
                  ],
                ],
              ),
            ),
          ),
          if (related.isNotEmpty)
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'Continue no acervo'),
                  SizedBox(
                    height: 236,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: related.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final entry = CatalogEntry.fromMedia(related[index]);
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
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _meta(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.hint),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(color: AppColors.hint, fontSize: 11)),
      ],
    );
  }
}

class _StatusNotice extends StatelessWidget {
  const _StatusNotice({required this.status});

  final ContentStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.warning,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Este registro ainda não está publicado publicamente. '
              'Status: ${status.label}.',
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: AppColors.secondaryText),
            ),
          ),
        ],
      ),
    );
  }
}
