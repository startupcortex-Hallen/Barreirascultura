import '../core/helpers/youtube_url.dart';
import 'enums.dart';
import 'model_parsing.dart';

class MediaItem {
  const MediaItem({
    required this.id,
    required this.title,
    this.description = '',
    this.kind = MediaKind.video,
    this.youtubeVideoId,
    this.thumbnailUrl,
    this.imageCredit,
    this.imageSourceUrl,
    this.storagePath,
    this.externalUrl,
    this.categoryId,
    this.categoryName,
    this.entityId,
    this.entityName,
    this.projectId,
    this.projectName,
    this.eventId,
    this.eventName,
    this.artistId,
    this.artistName,
    this.author,
    this.recordedAt,
    this.durationSeconds,
    this.tags = const [],
    this.visibility = MediaVisibility.public,
    this.status = ContentStatus.pending,
    this.featured = false,
    this.displayOrder = 0,
    this.createdBy,
    this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final MediaKind kind;
  final String? youtubeVideoId;
  final String? thumbnailUrl;
  final String? imageCredit;
  final String? imageSourceUrl;
  final String? storagePath;
  final String? externalUrl;
  final String? categoryId;
  final String? categoryName;
  final String? entityId;
  final String? entityName;
  final String? projectId;
  final String? projectName;
  final String? eventId;
  final String? eventName;
  final String? artistId;
  final String? artistName;
  final String? author;
  final DateTime? recordedAt;
  final int? durationSeconds;
  final List<String> tags;
  final MediaVisibility visibility;
  final ContentStatus status;
  final bool featured;
  final int displayOrder;
  final String? createdBy;
  final DateTime? createdAt;

  bool get isPlayable =>
      kind.isPlayable && YoutubeUrl.isValidId(youtubeVideoId);
  bool get isYoutube => YoutubeUrl.isValidId(youtubeVideoId);

  String? get thumbnailEfetiva {
    final thumb = thumbnailUrl?.trim();
    if (thumb != null && thumb.isNotEmpty) return thumb;
    if (isYoutube) return YoutubeUrl.thumbnailUrl(youtubeVideoId!);
    return null;
  }

  String get durationLabel {
    final total = durationSeconds ?? 0;
    if (total <= 0) return '';
    final duration = Duration(seconds: total);
    if (duration.inHours > 0) {
      return '${duration.inHours}h '
          '${duration.inMinutes.remainder(60).toString().padLeft(2, '0')}min';
    }
    return '${duration.inMinutes}min';
  }

  factory MediaItem.fromJson(Map<String, dynamic> json) {
    final category = parseMap(json['categories']);
    final entity = parseMap(json['entities']);
    final project = parseMap(json['projects']);
    final event = parseMap(json['events']);
    final artist = parseMap(json['artists']);
    return MediaItem(
      id: json['id']?.toString() ?? '',
      title: parseText(json['title']) ?? 'Registro cultural',
      description: parseText(json['description']) ?? '',
      kind: MediaKind.fromWire(json['kind'] ?? json['media_type']),
      youtubeVideoId: parseText(json['youtube_video_id']),
      thumbnailUrl: parseText(json['thumbnail_url']),
      imageCredit: parseText(json['image_credit']),
      imageSourceUrl: parseText(json['image_source_url']),
      storagePath: parseText(json['storage_path']),
      externalUrl: parseText(json['external_url']),
      categoryId: parseText(json['category_id']) ?? parseText(category?['id']),
      categoryName:
          parseText(json['category_name']) ?? parseText(category?['name']),
      entityId: parseText(json['entity_id']) ?? parseText(entity?['id']),
      entityName: parseText(json['entity_name']) ?? parseText(entity?['name']),
      projectId: parseText(json['project_id']) ?? parseText(project?['id']),
      projectName:
          parseText(json['project_name']) ?? parseText(project?['title']),
      eventId: parseText(json['event_id']) ?? parseText(event?['id']),
      eventName: parseText(json['event_name']) ?? parseText(event?['title']),
      artistId: parseText(json['artist_id']) ?? parseText(artist?['id']),
      artistName: parseText(json['artist_name']) ?? parseText(artist?['name']),
      author: parseText(json['author']),
      recordedAt: parseDateTime(json['recorded_at']),
      durationSeconds: json['duration_seconds'] == null
          ? null
          : parseInt(json['duration_seconds']),
      tags: parseStringList(json['tags']),
      visibility: MediaVisibility.fromWire(json['visibility']),
      status: ContentStatus.fromWire(json['status']),
      featured: parseBool(json['featured']),
      displayOrder: parseInt(json['display_order']),
      createdBy: parseText(json['created_by']),
      createdAt: parseDateTime(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'kind': kind.wire,
    'youtube_video_id': youtubeVideoId,
    'thumbnail_url': thumbnailUrl,
    'image_credit': imageCredit,
    'image_source_url': imageSourceUrl,
    'storage_path': storagePath,
    'external_url': externalUrl,
    'category_id': categoryId,
    'entity_id': entityId,
    'project_id': projectId,
    'event_id': eventId,
    'artist_id': artistId,
    'author': author,
    'recorded_at': recordedAt?.toIso8601String(),
    'duration_seconds': durationSeconds,
    'tags': tags,
    'visibility': visibility.wire,
    'status': status.wire,
    'featured': featured,
    'display_order': displayOrder,
    'created_by': createdBy,
  };

  MediaItem copyWith({
    String? id,
    String? title,
    String? description,
    MediaKind? kind,
    String? youtubeVideoId,
    String? thumbnailUrl,
    String? imageCredit,
    String? imageSourceUrl,
    String? storagePath,
    String? externalUrl,
    String? categoryId,
    String? categoryName,
    String? entityId,
    String? entityName,
    String? projectId,
    String? projectName,
    String? eventId,
    String? eventName,
    String? artistId,
    String? artistName,
    String? author,
    DateTime? recordedAt,
    int? durationSeconds,
    List<String>? tags,
    MediaVisibility? visibility,
    ContentStatus? status,
    bool? featured,
    int? displayOrder,
    String? createdBy,
    DateTime? createdAt,
  }) {
    return MediaItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      kind: kind ?? this.kind,
      youtubeVideoId: youtubeVideoId ?? this.youtubeVideoId,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      imageCredit: imageCredit ?? this.imageCredit,
      imageSourceUrl: imageSourceUrl ?? this.imageSourceUrl,
      storagePath: storagePath ?? this.storagePath,
      externalUrl: externalUrl ?? this.externalUrl,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      entityId: entityId ?? this.entityId,
      entityName: entityName ?? this.entityName,
      projectId: projectId ?? this.projectId,
      projectName: projectName ?? this.projectName,
      eventId: eventId ?? this.eventId,
      eventName: eventName ?? this.eventName,
      artistId: artistId ?? this.artistId,
      artistName: artistName ?? this.artistName,
      author: author ?? this.author,
      recordedAt: recordedAt ?? this.recordedAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      tags: tags ?? this.tags,
      visibility: visibility ?? this.visibility,
      status: status ?? this.status,
      featured: featured ?? this.featured,
      displayOrder: displayOrder ?? this.displayOrder,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
