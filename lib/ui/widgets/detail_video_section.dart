import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/media_item.dart';
import 'embedded_youtube_player.dart';
import 'section_header.dart';
import 'smart_image.dart';

class DetailVideoSection extends StatefulWidget {
  const DetailVideoSection({
    super.key,
    required this.videos,
    this.title = 'Assista agora',
    this.subtitle = 'Reproducao direto no aplicativo pelo player do YouTube',
    this.emptyMessage,
  });

  final List<MediaItem> videos;
  final String title;
  final String? subtitle;
  final String? emptyMessage;

  @override
  State<DetailVideoSection> createState() => _DetailVideoSectionState();
}

class _DetailVideoSectionState extends State<DetailVideoSection> {
  String? _selectedId;

  MediaItem? get _selected {
    if (widget.videos.isEmpty) return null;
    for (final item in widget.videos) {
      if (item.id == _selectedId) return item;
    }
    return widget.videos.first;
  }

  @override
  void didUpdateWidget(covariant DetailVideoSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videos.map((item) => item.id).join('|') !=
        widget.videos.map((item) => item.id).join('|')) {
      _selectedId = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final videos = widget.videos.where((item) => item.isPlayable).toList();
    if (videos.isEmpty) {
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
    final selected = _selected!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: widget.title, subtitle: widget.subtitle),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AppVideoPlayer(
            key: ValueKey(selected.id),
            videoId: selected.youtubeVideoId!,
            mediaId: selected.id,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                selected.title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  height: 1.25,
                ),
              ),
              if (selected.description.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  selected.description,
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
        if (videos.length > 1) ...[
          const SizedBox(height: 14),
          SizedBox(
            height: 186,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: videos.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final item = videos[index];
                return _VideoPickCard(
                  media: item,
                  selected: item.id == selected.id,
                  onTap: () => setState(() => _selectedId = item.id),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _VideoPickCard extends StatelessWidget {
  const _VideoPickCard({
    required this.media,
    required this.selected,
    required this.onTap,
  });

  final MediaItem media;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 196,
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
                    height: 104,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        SmartImage(url: media.thumbnailEfetiva),
                        Container(color: Colors.black.withValues(alpha: 0.18)),
                        const Center(
                          child: CircleAvatar(
                            radius: 17,
                            backgroundColor: Colors.black54,
                            child: Icon(
                              Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                        ),
                        if (media.durationLabel.isNotEmpty)
                          Positioned(
                            right: 6,
                            bottom: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                media.durationLabel,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 8,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  media.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
                if (media.author != null && media.author!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    media.author!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.hint,
                      fontSize: 9,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
