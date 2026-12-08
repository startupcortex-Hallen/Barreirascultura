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
import 'culture_repository.dart';
import 'demo_seed.dart';

class DemoCultureRepository implements CultureRepository {
  DemoCultureRepository()
    : _categories = List<CulturalCategory>.from(DemoSeed.categories),
      _entities = List<CulturalEntity>.from(DemoSeed.entities),
      _artists = List<CulturalArtist>.from(DemoSeed.artists),
      _projects = List<CulturalProject>.from(DemoSeed.projects),
      _media = List<MediaItem>.from(DemoSeed.media),
      _spaces = List<CulturalSpace>.from(DemoSeed.spaces),
      _events = List<CulturalEvent>.from(DemoSeed.events),
      _collections = List<CulturalCollection>.from(DemoSeed.collections),
      _sections = List<HomeSection>.from(DemoSeed.homeSections),
      _banners = List<HomeBanner>.from(DemoSeed.homeBanners);

  final List<CulturalCategory> _categories;
  final List<CulturalEntity> _entities;
  final List<CulturalArtist> _artists;
  final List<CulturalProject> _projects;
  final List<MediaItem> _media;
  final List<CulturalSpace> _spaces;
  final List<CulturalEvent> _events;
  final List<CulturalCollection> _collections;
  final List<HomeSection> _sections;
  final List<HomeBanner> _banners;
  final List<ModerationLog> _logs = [];
  final List<ContentReport> _reports = [];
  final Map<String, Set<String>> _favorites = {};
  final Map<String, Map<String, int>> _progress = {};
  final List<UserProfile> _profiles = [
    const UserProfile(
      id: 'demo-admin',
      fullName: 'Administrador Cultural',
      email: 'admin@barreirascultura.demo',
      role: UserRole.admin,
    ),
    const UserProfile(
      id: 'demo-colaborador',
      fullName: 'Colaborador Cultural',
      email: 'colaborador@barreirascultura.demo',
      role: UserRole.contributor,
    ),
    const UserProfile(
      id: 'demo-gestor',
      fullName: 'Gestor de Entidade',
      email: 'gestor@barreirascultura.demo',
      role: UserRole.entityManager,
    ),
  ];

  int _nextId = 1;

  String _id(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}-${_nextId++}';

  String _normalize(String value) {
    const withAccent = 'áàâãäéèêëíìîïóòôõöúùûüç';
    const withoutAccent = 'aaaaaeeeeiiiiooooouuuuc';
    var text = value.toLowerCase();
    for (var i = 0; i < withAccent.length; i++) {
      text = text.replaceAll(withAccent[i], withoutAccent[i]);
    }
    return text;
  }

  bool _match(String value, String query) =>
      _normalize(value).contains(_normalize(query));

  bool _isPublic(ContentStatus status, bool includePending) =>
      includePending || status == ContentStatus.approved;

  @override
  Future<List<CulturalCategory>> fetchCategories({
    bool includeInactive = false,
  }) async {
    final result =
        _categories.where((item) => includeInactive || item.active).toList()
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    return result;
  }

  @override
  Future<List<HomeSection>> fetchHomeSections({
    bool includeInactive = false,
  }) async {
    final result =
        _sections.where((item) => includeInactive || item.active).toList()
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    return result;
  }

  @override
  Future<List<HomeBanner>> fetchHomeBanners({
    bool includeInactive = false,
  }) async {
    final result =
        _banners.where((item) => includeInactive || item.active).toList()
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    return result;
  }

  @override
  Future<HomeBanner> saveHomeBanner(HomeBanner banner) async {
    final value = banner.id.isEmpty
        ? banner.copyWith(id: _id('banner'))
        : banner;
    final index = _banners.indexWhere((item) => item.id == value.id);
    if (index >= 0) {
      _banners[index] = value;
    } else {
      _banners.add(value);
    }
    _banners.sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    return value;
  }

  @override
  Future<void> deleteHomeBanner(String id) async {
    _banners.removeWhere((item) => item.id == id);
  }

  @override
  Future<List<CulturalCollection>> fetchCollections({
    bool includeInactive = false,
  }) async {
    final result =
        _collections.where((item) => includeInactive || item.active).toList()
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    return result;
  }

  @override
  Future<List<CulturalEntity>> fetchEntities({
    String? categoryId,
    String? query,
    String? createdBy,
    bool includePending = false,
  }) async {
    return _entities.where((item) {
      if (!_isPublic(item.status, includePending)) return false;
      if (categoryId != null && item.categoryId != categoryId) return false;
      if (createdBy != null && item.createdBy != createdBy) return false;
      if (query != null && query.trim().isNotEmpty) {
        final haystack =
            '${item.name} ${item.description} '
            '${item.history} ${item.categoryName ?? ''} '
            '${item.neighborhood ?? ''}';
        if (!_match(haystack, query)) return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<List<CulturalArtist>> fetchArtists({
    String? categoryId,
    String? query,
    String? createdBy,
    bool includePending = false,
  }) async {
    return _artists.where((item) {
      if (!_isPublic(item.status, includePending)) return false;
      if (categoryId != null && item.categoryId != categoryId) return false;
      if (createdBy != null && item.createdBy != createdBy) return false;
      if (query != null && query.trim().isNotEmpty) {
        final haystack =
            '${item.name} ${item.artisticName ?? ''} '
            '${item.biography} ${item.categoryName ?? ''}';
        if (!_match(haystack, query)) return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<List<CulturalProject>> fetchProjects({
    String? categoryId,
    String? query,
    String? createdBy,
    bool includePending = false,
  }) async {
    return _projects.where((item) {
      if (!_isPublic(item.status, includePending)) return false;
      if (categoryId != null && item.categoryId != categoryId) return false;
      if (createdBy != null && item.createdBy != createdBy) return false;
      if (query != null && query.trim().isNotEmpty) {
        final haystack =
            '${item.title} ${item.description} '
            '${item.objectives} ${item.categoryName ?? ''} '
            '${item.entityName ?? ''}';
        if (!_match(haystack, query)) return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<List<MediaItem>> fetchMedia({
    String? categoryId,
    String? query,
    MediaKind? kind,
    String? createdBy,
    bool includePending = false,
    bool featuredOnly = false,
  }) async {
    final result = _media.where((item) {
      if (!_isPublic(item.status, includePending)) return false;
      if (categoryId != null && item.categoryId != categoryId) return false;
      if (kind != null && item.kind != kind) return false;
      if (createdBy != null && item.createdBy != createdBy) return false;
      if (featuredOnly && !item.featured) return false;
      if (query != null && query.trim().isNotEmpty) {
        final haystack =
            '${item.title} ${item.description} '
            '${item.categoryName ?? ''} ${item.entityName ?? ''} '
            '${item.projectName ?? ''} ${item.author ?? ''} '
            '${item.tags.join(' ')}';
        if (!_match(haystack, query)) return false;
      }
      return true;
    }).toList()..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    return result;
  }

  @override
  Future<List<CulturalSpace>> fetchSpaces({
    String? categoryId,
    String? query,
    String? createdBy,
    bool includePending = false,
  }) async {
    return _spaces.where((item) {
      if (!_isPublic(item.status, includePending)) return false;
      if (categoryId != null && item.categoryId != categoryId) return false;
      if (createdBy != null && item.createdBy != createdBy) return false;
      if (query != null && query.trim().isNotEmpty) {
        final haystack =
            '${item.name} ${item.description} '
            '${item.address ?? ''} ${item.neighborhood ?? ''} '
            '${item.categoryName ?? ''}';
        if (!_match(haystack, query)) return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<List<CulturalEvent>> fetchEvents({
    String? categoryId,
    String? entityId,
    String? projectId,
    String? query,
    String? createdBy,
    bool includePending = false,
  }) async {
    final result =
        _events.where((item) {
          if (!_isPublic(item.status, includePending)) return false;
          if (categoryId != null && item.categoryId != categoryId) return false;
          if (entityId != null && item.entityId != entityId) return false;
          if (projectId != null && item.projectId != projectId) return false;
          if (createdBy != null && item.createdBy != createdBy) return false;
          if (query != null && query.trim().isNotEmpty) {
            final haystack =
                '${item.title} ${item.description} '
                '${item.categoryName ?? ''} ${item.entityName ?? ''} '
                '${item.projectName ?? ''} ${item.location ?? ''} '
                '${item.neighborhood ?? ''}';
            if (!_match(haystack, query)) return false;
          }
          return true;
        }).toList()..sort((a, b) {
          final aDate = a.startAt;
          final bDate = b.startAt;
          if (aDate == null && bDate == null) return a.title.compareTo(b.title);
          if (aDate == null) return 1;
          if (bDate == null) return -1;
          return bDate.compareTo(aDate);
        });
    return result;
  }

  @override
  Future<MediaItem?> fetchMediaById(String id) async {
    for (final item in _media) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<Set<String>> fetchFavoriteIds(String userId) async {
    return Set<String>.from(_favorites[userId] ?? const {});
  }

  @override
  Future<void> setFavorite({
    required String userId,
    required String mediaId,
    required bool favorite,
  }) async {
    final ids = _favorites.putIfAbsent(userId, () => <String>{});
    if (favorite) {
      ids.add(mediaId);
    } else {
      ids.remove(mediaId);
    }
  }

  @override
  Future<int?> fetchProgress({
    required String userId,
    required String mediaId,
  }) async {
    return _progress[userId]?[mediaId];
  }

  @override
  Future<void> saveProgress({
    required String userId,
    required String mediaId,
    required int positionSeconds,
    required int durationSeconds,
  }) async {
    final items = _progress.putIfAbsent(userId, () => <String, int>{});
    items[mediaId] = positionSeconds;
  }

  CulturalCategory _categoryById(String? id) {
    if (id == null) return _fallbackCategory;
    return _categories.firstWhere(
      (item) => item.id == id,
      orElse: () => _fallbackCategory,
    );
  }

  static const _fallbackCategory = CulturalCategory(id: '', name: '');

  String? _entityName(String? id) {
    if (id == null) return null;
    for (final item in _entities) {
      if (item.id == id) return item.name;
    }
    return null;
  }

  String? _projectName(String? id) {
    if (id == null) return null;
    for (final item in _projects) {
      if (item.id == id) return item.title;
    }
    return null;
  }

  String? _artistName(String? id) {
    if (id == null) return null;
    for (final item in _artists) {
      if (item.id == id) return item.displayName;
    }
    return null;
  }

  String? _eventName(String? id) {
    if (id == null) return null;
    for (final item in _events) {
      if (item.id == id) return item.title;
    }
    return null;
  }

  @override
  Future<CulturalCategory> saveCategory(CulturalCategory category) async {
    final value = category.id.isEmpty
        ? category.copyWith(id: _id('cat'))
        : category;
    final index = _categories.indexWhere((item) => item.id == value.id);
    if (index >= 0) {
      _categories[index] = value;
    } else {
      _categories.add(value);
    }
    return value;
  }

  @override
  Future<CulturalEntity> saveEntity(CulturalEntity entity) async {
    final value = entity.id.isEmpty ? entity.copyWith(id: _id('ent')) : entity;
    final withCategory = value.copyWith(
      categoryName: _categoryById(value.categoryId).name,
    );
    final index = _entities.indexWhere((item) => item.id == withCategory.id);
    if (index >= 0) {
      _entities[index] = withCategory;
    } else {
      _entities.insert(0, withCategory);
    }
    return withCategory;
  }

  @override
  Future<CulturalArtist> saveArtist(CulturalArtist artist) async {
    final value = artist.id.isEmpty ? artist.copyWith(id: _id('art')) : artist;
    final withCategory = value.copyWith(
      categoryName: _categoryById(value.categoryId).name,
    );
    final index = _artists.indexWhere((item) => item.id == withCategory.id);
    if (index >= 0) {
      _artists[index] = withCategory;
    } else {
      _artists.insert(0, withCategory);
    }
    return withCategory;
  }

  @override
  Future<CulturalProject> saveProject(CulturalProject project) async {
    final value = project.id.isEmpty
        ? project.copyWith(id: _id('proj'))
        : project;
    final withCategory = value.copyWith(
      categoryName: _categoryById(value.categoryId).name,
      entityName: _entityName(value.entityId),
    );
    final index = _projects.indexWhere((item) => item.id == withCategory.id);
    if (index >= 0) {
      _projects[index] = withCategory;
    } else {
      _projects.insert(0, withCategory);
    }
    return withCategory;
  }

  @override
  Future<MediaItem> saveMedia(MediaItem media) async {
    final value = media.id.isEmpty ? media.copyWith(id: _id('media')) : media;
    final withNames = value.copyWith(
      categoryName: _categoryById(value.categoryId).name,
      entityName: _entityName(value.entityId),
      projectName: _projectName(value.projectId),
      eventName: _eventName(value.eventId),
      artistName: _artistName(value.artistId),
    );
    final index = _media.indexWhere((item) => item.id == withNames.id);
    if (index >= 0) {
      _media[index] = withNames;
    } else {
      _media.insert(0, withNames);
    }
    return withNames;
  }

  @override
  Future<CulturalSpace> saveSpace(CulturalSpace space) async {
    final value = space.id.isEmpty ? space.copyWith(id: _id('space')) : space;
    final withCategory = value.copyWith(
      categoryName: _categoryById(value.categoryId).name,
    );
    final index = _spaces.indexWhere((item) => item.id == withCategory.id);
    if (index >= 0) {
      _spaces[index] = withCategory;
    } else {
      _spaces.insert(0, withCategory);
    }
    return withCategory;
  }

  @override
  Future<CulturalEvent> saveEvent(CulturalEvent event) async {
    final value = event.id.isEmpty ? event.copyWith(id: _id('event')) : event;
    final withNames = value.copyWith(
      categoryName: _categoryById(value.categoryId).name,
      entityName: _entityName(value.entityId),
      projectName: _projectName(value.projectId),
    );
    final index = _events.indexWhere((item) => item.id == withNames.id);
    if (index >= 0) {
      _events[index] = withNames;
    } else {
      _events.insert(0, withNames);
    }
    return withNames;
  }

  @override
  Future<HomeSection> saveHomeSection(HomeSection section) async {
    final value = section.id.isEmpty
        ? section.copyWith(id: _id('section'))
        : section;
    final index = _sections.indexWhere((item) => item.id == value.id);
    if (index >= 0) {
      _sections[index] = value;
    } else {
      _sections.add(value);
    }
    _sections.sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    return value;
  }

  @override
  Future<CulturalCollection> saveCollection(
    CulturalCollection collection,
  ) async {
    final value = collection.id.isEmpty
        ? collection.copyWith(id: _id('col'))
        : collection;
    final index = _collections.indexWhere((item) => item.id == value.id);
    if (index >= 0) {
      _collections[index] = value;
    } else {
      _collections.add(value);
    }
    return value;
  }

  @override
  Future<void> deleteContent(ContentType type, String id) async {
    switch (type) {
      case ContentType.media:
        _media.removeWhere((item) => item.id == id);
        break;
      case ContentType.entity:
        _entities.removeWhere((item) => item.id == id);
        break;
      case ContentType.project:
        _projects.removeWhere((item) => item.id == id);
        break;
      case ContentType.artist:
        _artists.removeWhere((item) => item.id == id);
        break;
      case ContentType.space:
        _spaces.removeWhere((item) => item.id == id);
        break;
      case ContentType.event:
        _events.removeWhere((item) => item.id == id);
        break;
    }
  }

  @override
  Future<void> updateContentStatus({
    required ContentType type,
    required String id,
    required ContentStatus status,
    required String moderatorId,
    String? reason,
  }) async {
    switch (type) {
      case ContentType.media:
        final index = _media.indexWhere((item) => item.id == id);
        if (index >= 0) _media[index] = _media[index].copyWith(status: status);
        break;
      case ContentType.entity:
        final index = _entities.indexWhere((item) => item.id == id);
        if (index >= 0) {
          _entities[index] = _entities[index].copyWith(status: status);
        }
        break;
      case ContentType.project:
        final index = _projects.indexWhere((item) => item.id == id);
        if (index >= 0) {
          _projects[index] = _projects[index].copyWith(status: status);
        }
        break;
      case ContentType.artist:
        final index = _artists.indexWhere((item) => item.id == id);
        if (index >= 0) {
          _artists[index] = _artists[index].copyWith(status: status);
        }
        break;
      case ContentType.space:
        final index = _spaces.indexWhere((item) => item.id == id);
        if (index >= 0) {
          _spaces[index] = _spaces[index].copyWith(status: status);
        }
        break;
      case ContentType.event:
        final index = _events.indexWhere((item) => item.id == id);
        if (index >= 0) {
          _events[index] = _events[index].copyWith(status: status);
        }
        break;
    }
    _logs.insert(
      0,
      ModerationLog(
        id: _id('log'),
        contentType: type,
        contentId: id,
        action: status.wire,
        moderatorId: moderatorId,
        reason: reason,
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<List<ModerationLog>> fetchModerationLogs({int limit = 50}) async {
    return _logs.take(limit).toList();
  }

  @override
  Future<void> submitReport(ContentReport report) async {
    _reports.add(report);
  }

  @override
  Future<List<UserProfile>> fetchProfiles() async {
    return List<UserProfile>.from(_profiles);
  }

  @override
  Future<void> updateUserRole(String userId, UserRole role) async {
    final index = _profiles.indexWhere((item) => item.id == userId);
    if (index >= 0) {
      _profiles[index] = _profiles[index].copyWith(role: role);
    }
  }
}
