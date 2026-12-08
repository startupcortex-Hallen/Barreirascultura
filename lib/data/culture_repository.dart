import '../models/artist.dart';
import '../models/category.dart';
import '../models/collection.dart';
import '../models/cultural_entity.dart';
import '../models/cultural_event.dart';
import '../models/cultural_project.dart';
import '../models/cultural_space.dart';
import '../models/enums.dart';
import '../models/home_banner.dart';
import '../models/media_item.dart';
import '../models/moderation.dart';
import '../models/profile.dart';

abstract class CultureRepository {
  Future<List<CulturalCategory>> fetchCategories({bool includeInactive = false});

  Future<List<HomeSection>> fetchHomeSections({bool includeInactive = false});

  Future<List<HomeBanner>> fetchHomeBanners({bool includeInactive = false});

  Future<HomeBanner> saveHomeBanner(HomeBanner banner);

  Future<void> deleteHomeBanner(String id);

  Future<List<CulturalCollection>> fetchCollections({
    bool includeInactive = false,
  });

  Future<List<CulturalEntity>> fetchEntities({
    String? categoryId,
    String? query,
    String? createdBy,
    bool includePending = false,
  });

  Future<List<CulturalArtist>> fetchArtists({
    String? categoryId,
    String? query,
    String? createdBy,
    bool includePending = false,
  });

  Future<List<CulturalProject>> fetchProjects({
    String? categoryId,
    String? query,
    String? createdBy,
    bool includePending = false,
  });

  Future<List<MediaItem>> fetchMedia({
    String? categoryId,
    String? query,
    MediaKind? kind,
    String? createdBy,
    bool includePending = false,
    bool featuredOnly = false,
  });

  Future<List<CulturalSpace>> fetchSpaces({
    String? categoryId,
    String? query,
    String? createdBy,
    bool includePending = false,
  });

  Future<MediaItem?> fetchMediaById(String id);

  Future<Set<String>> fetchFavoriteIds(String userId);

  Future<void> setFavorite({
    required String userId,
    required String mediaId,
    required bool favorite,
  });

  Future<int?> fetchProgress({
    required String userId,
    required String mediaId,
  });

  Future<void> saveProgress({
    required String userId,
    required String mediaId,
    required int positionSeconds,
    required int durationSeconds,
  });

  Future<CulturalCategory> saveCategory(CulturalCategory category);

  Future<CulturalEntity> saveEntity(CulturalEntity entity);

  Future<CulturalArtist> saveArtist(CulturalArtist artist);

  Future<CulturalProject> saveProject(CulturalProject project);

  Future<MediaItem> saveMedia(MediaItem media);

  Future<CulturalSpace> saveSpace(CulturalSpace space);

  Future<List<CulturalEvent>> fetchEvents({
    String? categoryId,
    String? entityId,
    String? projectId,
    String? query,
    String? createdBy,
    bool includePending = false,
  });

  Future<CulturalEvent> saveEvent(CulturalEvent event);

  Future<HomeSection> saveHomeSection(HomeSection section);

  Future<CulturalCollection> saveCollection(CulturalCollection collection);

  Future<void> deleteContent(ContentType type, String id);

  Future<void> updateContentStatus({
    required ContentType type,
    required String id,
    required ContentStatus status,
    required String moderatorId,
    String? reason,
  });

  Future<List<ModerationLog>> fetchModerationLogs({int limit = 50});

  Future<void> submitReport(ContentReport report);

  Future<List<UserProfile>> fetchProfiles();

  Future<void> updateUserRole(String userId, UserRole role);
}
