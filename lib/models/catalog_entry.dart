import 'artist.dart';
import 'cultural_entity.dart';
import 'cultural_event.dart';
import 'cultural_project.dart';
import 'cultural_space.dart';
import 'enums.dart';
import 'media_item.dart';

class CatalogEntry {
  const CatalogEntry({
    required this.type,
    required this.id,
    required this.title,
    this.subtitle,
    this.description,
    this.imageUrl,
    this.badge,
    this.playable = false,
    this.youtubeVideoId,
    this.status = ContentStatus.approved,
    this.meta,
  });

  final ContentType type;
  final String id;
  final String title;
  final String? subtitle;
  final String? description;
  final String? imageUrl;
  final String? badge;
  final bool playable;
  final String? youtubeVideoId;
  final ContentStatus status;
  final String? meta;

  factory CatalogEntry.fromMedia(MediaItem media) {
    return CatalogEntry(
      type: ContentType.media,
      id: media.id,
      title: media.title,
      subtitle: media.entityName ?? media.categoryName,
      description: media.description,
      imageUrl: media.thumbnailEfetiva,
      badge: media.kind.label,
      playable: media.isPlayable,
      youtubeVideoId: media.youtubeVideoId,
      status: media.status,
      meta: media.durationLabel.isEmpty ? media.author : media.durationLabel,
    );
  }

  factory CatalogEntry.fromEntity(CulturalEntity entity) {
    return CatalogEntry(
      type: ContentType.entity,
      id: entity.id,
      title: entity.name,
      subtitle: entity.categoryName,
      description: entity.description,
      imageUrl: entity.coverUrl ?? entity.logoUrl,
      badge: 'Entidade',
      status: entity.status,
      meta: entity.neighborhood,
    );
  }

  factory CatalogEntry.fromProject(CulturalProject project) {
    return CatalogEntry(
      type: ContentType.project,
      id: project.id,
      title: project.title,
      subtitle: project.entityName ?? project.categoryName,
      description: project.description,
      imageUrl: project.coverUrl,
      badge: 'Projeto',
      status: project.status,
      meta: project.periodLabel,
    );
  }

  factory CatalogEntry.fromArtist(CulturalArtist artist) {
    return CatalogEntry(
      type: ContentType.artist,
      id: artist.id,
      title: artist.displayName,
      subtitle: artist.categoryName,
      description: artist.biography,
      imageUrl: artist.photoUrl,
      badge: 'Artista',
      status: artist.status,
    );
  }

  factory CatalogEntry.fromSpace(CulturalSpace space) {
    return CatalogEntry(
      type: ContentType.space,
      id: space.id,
      title: space.name,
      subtitle: space.categoryName,
      description: space.description,
      imageUrl: space.imageUrl,
      badge: 'Espaco cultural',
      status: space.status,
      meta: space.locationLabel,
    );
  }

  factory CatalogEntry.fromEvent(CulturalEvent event) {
    return CatalogEntry(
      type: ContentType.event,
      id: event.id,
      title: event.title,
      subtitle: event.entityName ?? event.categoryName,
      description: event.description,
      imageUrl: event.coverUrl,
      badge: 'Temporada',
      status: event.status,
      meta: event.periodLabel,
    );
  }
}
