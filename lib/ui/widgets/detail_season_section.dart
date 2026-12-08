import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../models/cultural_event.dart';
import '../../models/media_item.dart';
import 'embedded_youtube_player.dart';
import 'section_header.dart';
import 'smart_image.dart';

class DetailSeasonSection extends StatefulWidget {
  const DetailSeasonSection({
    super.key,
    required this.events,
    required this.media,
    this.title = 'Temporadas e eventos',
    this.subtitle = 'Assista aos eventos completos como episódios',
    this.emptyMessage,
  });

  final List<CulturalEvent> events;
  final List<MediaItem> media;
  final String title;
  final String? subtitle;
  final String? emptyMessage;

  @override
  State<DetailSeasonSection> createState() => _DetailSeasonSectionState();
}

class _DetailSeasonSectionState extends State<DetailSeasonSection> {
  static const _orphanKey = '__orphan__';
  String? _selectedSeason;
  String? _selectedEpisode;

  List<_SeasonGroup> _buildGroups() {
    final knownEventIds = widget.events.map((event) => event.id).toSet();
    final groups = <_SeasonGroup>[];
    for (final event in widget.events) {
      final episodes = widget.media
          .where((item) => item.isPlayable && item.eventId == event.id)
          .toList();
      if (episodes.isEmpty) continue;
      groups.add(_SeasonGroup(event: event, episodes: episodes));
    }
    final orphan = widget.media
        .where(
          (item) =>
              item.isPlayable &&
              (item.eventId == null ||
                  item.eventId!.isEmpty ||
                  !knownEventIds.contains(item.eventId)),
        )
        .toList();
    if (orphan.isNotEmpty) {
      groups.add(
        _SeasonGroup(
          event: null,
          title: 'Registros avulsos',
          description:
              'Vídeos que ainda não foram vinculados a um evento ou temporada.',
          coverUrl: orphan.first.thumbnailEfetiva,
          episodes: orphan,
        ),
      );
    }
    return groups;
  }

  _SeasonGroup _group(List<_SeasonGroup> groups) {
    for (final group in groups) {
      if (group.key == _selectedSeason) return group;
    }
    return groups.first;
  }

  MediaItem _episode(_SeasonGroup group) {
    for (final item in group.episodes) {
      if (item.id == _selectedEpisode) return item;
    }
    return group.episodes.first;
  }

  @override
  void didUpdateWidget(covariant DetailSeasonSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldIds =
        oldWidget.events.map((event) => event.id).join('|') +
        oldWidget.media.map((item) => item.id).join('|');
    final newIds =
        widget.events.map((event) => event.id).join('|') +
        widget.media.map((item) => item.id).join('|');
    if (oldIds != newIds) {
      _selectedSeason = null;
      _selectedEpisode = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final groups = _buildGroups();
    if (groups.isEmpty) {
      if (widget.emptyMessage == null) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.outline),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.ondemand_video_outlined,
                color: AppColors.brandGreenLight,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.emptyMessage!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.secondaryText,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    final group = _group(groups);
    final episode = _episode(group);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: widget.title, subtitle: widget.subtitle),
        if (groups.length > 1)
          SizedBox(
            height: 176,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: groups.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final item = groups[index];
                return _SeasonCard(
                  group: item,
                  selected: item.key == group.key,
                  onTap: () => setState(() {
                    _selectedSeason = item.key;
                    _selectedEpisode = null;
                  }),
                );
              },
            ),
          ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _SeasonHeader(group: group),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AppVideoPlayer(
            key: ValueKey(episode.id),
            videoId: episode.youtubeVideoId!,
            mediaId: episode.id,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                episode.title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  height: 1.25,
                ),
              ),
              if (episode.description.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  episode.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.secondaryText,
                    height: 1.45,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text(
                'Episódios',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(width: 8),
              Text(
                '${group.episodes.length}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.brandGreenLight,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < group.episodes.length; i++)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: _EpisodeTile(
              index: i + 1,
              media: group.episodes[i],
              selected: group.episodes[i].id == episode.id,
              onTap: () => setState(() {
                _selectedSeason = group.key;
                _selectedEpisode = group.episodes[i].id;
              }),
            ),
          ),
      ],
    );
  }
}

class _SeasonGroup {
  _SeasonGroup({
    required this.event,
    required this.episodes,
    String? title,
    String? description,
    String? coverUrl,
  }) : title = title ?? event?.title ?? 'Temporada',
       description = description ?? event?.description ?? '',
       coverUrl =
           coverUrl ?? event?.coverUrl ?? episodes.first.thumbnailEfetiva;

  final CulturalEvent? event;
  final List<MediaItem> episodes;
  final String title;
  final String description;
  final String? coverUrl;

  String get key => event?.id ?? _DetailSeasonSectionState._orphanKey;

  String get periodLabel => event?.periodLabel ?? 'Registros avulsos';

  String get locationLabel {
    final event = this.event;
    if (event == null) return 'Acervo audiovisual';
    final parts = [
      event.location,
      event.neighborhood,
    ].where((item) => item != null && item.trim().isNotEmpty).cast<String>();
    return parts.isEmpty ? 'Barreiras, Bahia' : parts.join(' - ');
  }
}

class _SeasonCard extends StatelessWidget {
  const _SeasonCard({
    required this.group,
    required this.selected,
    required this.onTap,
  });

  final _SeasonGroup group;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 152,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.brandGreenLight : AppColors.outline,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    height: 84,
                    width: double.infinity,
                    child: SmartImage(
                      url: group.coverUrl,
                      fallbackIcon: Icons.event_outlined,
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  group.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${group.episodes.length} episódios',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.brandGreenLight,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SeasonHeader extends StatelessWidget {
  const _SeasonHeader({required this.group});

  final _SeasonGroup group;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: AppColors.surfaceVariant,
                ),
                clipBehavior: Clip.antiAlias,
                child: SmartImage(
                  url: group.coverUrl,
                  fallbackIcon: Icons.event_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${group.periodLabel} • ${group.locationLabel}',
                      style: Theme.of(
                        context,
                      ).textTheme.labelSmall?.copyWith(color: AppColors.hint),
                    ),
                  ],
                ),
              ),
              if (group.event != null)
                TextButton(
                  onPressed: () => context.push('/evento/${group.event!.id}'),
                  child: const Text('Ver evento'),
                ),
            ],
          ),
          if (group.description.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              group.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.secondaryText,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EpisodeTile extends StatelessWidget {
  const _EpisodeTile({
    required this.index,
    required this.media,
    required this.selected,
    required this.onTap,
  });

  final int index;
  final MediaItem media;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Ink(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.brandGreen.withValues(alpha: 0.08)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.brandGreenLight : AppColors.outline,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 20,
              child: Text(
                index.toString().padLeft(2, '0'),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: selected ? AppColors.brandGreenLight : AppColors.hint,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 112,
                height: 68,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    SmartImage(url: media.thumbnailEfetiva),
                    Container(color: Colors.black.withValues(alpha: 0.2)),
                    const Center(
                      child: CircleAvatar(
                        radius: 15,
                        backgroundColor: Colors.black54,
                        child: Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    media.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                  if (media.description.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      media.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.secondaryText,
                        height: 1.35,
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (media.author != null) media.author!,
                      if (media.durationLabel.isNotEmpty) media.durationLabel,
                    ].join(' • '),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.hint,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
