import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/security/rate_limiter.dart';
import '../data/culture_repository.dart';
import '../models/artist.dart';
import '../models/catalog_entry.dart';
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
import 'auth_provider.dart';

class CatalogProvider extends ChangeNotifier {
  CatalogProvider(this._repository, this._auth) {
    _auth.addListener(_onAuthChanged);
    _userId = _auth.profile?.id;
  }

  final CultureRepository _repository;
  final AuthProvider _auth;

  List<CulturalCategory> _categories = [];
  List<HomeSection> _homeSections = [];
  List<HomeBanner> _homeBanners = [];
  List<CulturalCollection> _collections = [];
  List<MediaItem> _media = [];
  List<CulturalEntity> _entities = [];
  List<CulturalEvent> _events = [];
  List<CulturalArtist> _artists = [];
  List<CulturalProject> _projects = [];
  List<CulturalSpace> _spaces = [];
  Set<String> _favoriteIds = {};
  String? _userId;

  bool _loading = false;
  bool _loaded = false;
  String? _error;

  List<CulturalCategory> get categories => _categories;
  List<HomeSection> get homeSections => _homeSections;
  List<HomeBanner> get homeBanners => _homeBanners;
  List<CulturalCollection> get collections => _collections;
  List<MediaItem> get media => _media;
  List<CulturalEntity> get entities => _entities;
  List<CulturalEvent> get events => _events;
  List<CulturalArtist> get artists => _artists;
  List<CulturalProject> get projects => _projects;
  List<CulturalSpace> get spaces => _spaces;
  Set<String> get favoriteIds => _favoriteIds;

  bool get loading => _loading;
  bool get loaded => _loaded;
  String? get error => _error;
  bool get isEmpty => _media.isEmpty && _entities.isEmpty && _projects.isEmpty;
  int get categoryCount => _categories.length;
  int get entityCount => _entities.length;
  int get artistCount => _artists.length;
  int get projectCount => _projects.length;
  int get mediaCount => _media.length;
  int get eventCount => _events.length;
  int get spaceCount => _spaces.length;

  Future<void> loadIfNeeded() async {
    if (_loaded || _loading) return;
    await load();
  }

  Future<void> load({bool force = false}) async {
    if (_loading) return;
    if (_loaded && !force) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final results = await Future.wait<dynamic>([
        _repository.fetchCategories(),
        _repository.fetchHomeSections(),
        _repository.fetchCollections(),
        _repository.fetchHomeBanners(),
        _repository.fetchMedia(),
        _repository.fetchEntities(),
        _repository.fetchArtists(),
        _repository.fetchProjects(),
        _repository.fetchSpaces(),
        _repository.fetchEvents(),
        _loadFavorites(),
      ]);
      _categories = (results[0] as List).cast<CulturalCategory>();
      _homeSections = (results[1] as List).cast<HomeSection>();
      _collections = (results[2] as List).cast<CulturalCollection>();
      _homeBanners = (results[3] as List).cast<HomeBanner>();
      _media = (results[4] as List).cast<MediaItem>();
      _entities = (results[5] as List).cast<CulturalEntity>();
      _artists = (results[6] as List).cast<CulturalArtist>();
      _projects = (results[7] as List).cast<CulturalProject>();
      _spaces = (results[8] as List).cast<CulturalSpace>();
      _events = (results[9] as List).cast<CulturalEvent>();
      _favoriteIds = results[10] as Set<String>;
      _loaded = true;
    } catch (error) {
      _error = 'Nao foi possivel carregar o acervo agora.';
      debugPrint('Erro ao carregar catalogo: $error');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => load(force: true);

  Future<Set<String>> _loadFavorites() async {
    final id = _auth.profile?.id;
    _userId = id;
    if (id == null) return {};
    try {
      return await _repository.fetchFavoriteIds(id);
    } catch (error) {
      debugPrint('Falha ao carregar favoritos: $error');
      return {};
    }
  }

  void _onAuthChanged() {
    final id = _auth.profile?.id;
    if (id == _userId) return;
    _userId = id;
    refreshUserData();
  }

  Future<void> refreshUserData() async {
    final id = _auth.profile?.id;
    _userId = id;
    if (id == null) {
      if (_favoriteIds.isNotEmpty) {
        _favoriteIds = {};
        notifyListeners();
      }
      return;
    }
    try {
      _favoriteIds = await _repository.fetchFavoriteIds(id);
      notifyListeners();
    } catch (error) {
      debugPrint('Falha ao atualizar favoritos: $error');
    }
  }

  bool isFavorite(String mediaId) => _favoriteIds.contains(mediaId);

  Future<void> toggleFavorite(String mediaId) async {
    final id = _auth.profile?.id;
    if (id == null) return;
    final adding = !_favoriteIds.contains(mediaId);
    if (adding) {
      _favoriteIds.add(mediaId);
    } else {
      _favoriteIds.remove(mediaId);
    }
    notifyListeners();
    try {
      await _repository.setFavorite(
        userId: id,
        mediaId: mediaId,
        favorite: adding,
      );
    } catch (error) {
      if (adding) {
        _favoriteIds.remove(mediaId);
      } else {
        _favoriteIds.add(mediaId);
      }
      notifyListeners();
      debugPrint('Falha ao atualizar favorito: $error');
    }
  }

  CulturalCollection? collectionById(String? id) {
    if (id == null) return null;
    for (final item in _collections) {
      if (item.id == id) return item;
    }
    return null;
  }

  CulturalCategory? categoryById(String? id) {
    if (id == null) return null;
    for (final category in _categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  MediaItem? mediaById(String id) {
    for (final item in _media) {
      if (item.id == id) return item;
    }
    return null;
  }

  Future<MediaItem?> findMediaById(String id) async {
    final cached = mediaById(id);
    if (cached != null) return cached;
    try {
      return await _repository.fetchMediaById(id);
    } catch (error) {
      debugPrint('Falha ao buscar midia: $error');
      return null;
    }
  }

  CulturalEntity? entityById(String id) {
    for (final item in _entities) {
      if (item.id == id) return item;
    }
    return null;
  }

  CulturalProject? projectById(String id) {
    for (final item in _projects) {
      if (item.id == id) return item;
    }
    return null;
  }

  CulturalArtist? artistById(String id) {
    for (final item in _artists) {
      if (item.id == id) return item;
    }
    return null;
  }

  CulturalSpace? spaceById(String id) {
    for (final item in _spaces) {
      if (item.id == id) return item;
    }
    return null;
  }

  CulturalEvent? eventById(String id) {
    for (final item in _events) {
      if (item.id == id) return item;
    }
    return null;
  }

  List<MediaItem> mediaForEvent(String eventId) {
    return _media.where((item) => item.eventId == eventId).toList();
  }

  List<CulturalEvent> eventsForCategory(String? categoryId) {
    if (categoryId == null) return const [];
    return _events.where((item) => item.categoryId == categoryId).toList();
  }

  List<CulturalEvent> eventsForEntity(String? entityId) {
    if (entityId == null) return const [];
    return _events.where((item) => item.entityId == entityId).toList();
  }

  List<CulturalEvent> eventsForProject(String? projectId) {
    if (projectId == null) return const [];
    return _events.where((item) => item.projectId == projectId).toList();
  }

  List<MediaItem> mediaForCategory(String categoryId) {
    return _media.where((item) => item.categoryId == categoryId).toList();
  }

  List<CatalogEntry> get featuredEntries {
    final featured = _media.where((item) => item.featured).toList();
    final source = featured.isNotEmpty ? featured : _media;
    return source.take(6).map(CatalogEntry.fromMedia).toList();
  }

  List<CatalogEntry> entriesForSection(HomeSection section) {
    final List<CatalogEntry> entries;
    switch (section.type) {
      case HomeSectionType.hero:
        entries = featuredEntries;
        break;
      case HomeSectionType.categoryRail:
        entries = const [];
        break;
      case HomeSectionType.mediaRail:
        if (section.collectionId != null && section.collectionId!.isNotEmpty) {
          entries = _entriesForCollection(section.collectionId!);
        } else {
          entries = _media
              .where(
                (item) =>
                    section.categoryId == null ||
                    item.categoryId == section.categoryId,
              )
              .map(CatalogEntry.fromMedia)
              .toList();
        }
        break;
      case HomeSectionType.entityRail:
        entries = _entities
            .where(
              (item) =>
                  section.categoryId == null ||
                  item.categoryId == section.categoryId,
            )
            .map(CatalogEntry.fromEntity)
            .toList();
        break;
      case HomeSectionType.artistRail:
        entries = _artists
            .where(
              (item) =>
                  section.categoryId == null ||
                  item.categoryId == section.categoryId,
            )
            .map(CatalogEntry.fromArtist)
            .toList();
        break;
      case HomeSectionType.projectRail:
        entries = _projects
            .where(
              (item) =>
                  section.categoryId == null ||
                  item.categoryId == section.categoryId,
            )
            .map(CatalogEntry.fromProject)
            .toList();
        break;
      case HomeSectionType.spaceRail:
        entries = _spaces
            .where(
              (item) =>
                  section.categoryId == null ||
                  item.categoryId == section.categoryId,
            )
            .map(CatalogEntry.fromSpace)
            .toList();
        break;
      case HomeSectionType.editorial:
        entries = featuredEntries;
        break;
    }
    final limit = section.maxItems <= 0 ? 12 : section.maxItems;
    return entries.take(limit).toList();
  }

  List<CatalogEntry> entriesForCollectionId(String collectionId) {
    return _entriesForCollection(collectionId);
  }

  List<CatalogEntry> _entriesForCollection(String collectionId) {
    CulturalCollection? collection;
    for (final item in _collections) {
      if (item.id == collectionId) {
        collection = item;
        break;
      }
    }
    if (collection == null) return const [];
    final result = <CatalogEntry>[];
    for (final id in collection.itemIds) {
      final media = mediaById(id);
      if (media != null) {
        result.add(CatalogEntry.fromMedia(media));
        continue;
      }
      final entity = entityById(id);
      if (entity != null) {
        result.add(CatalogEntry.fromEntity(entity));
        continue;
      }
      final project = projectById(id);
      if (project != null) {
        result.add(CatalogEntry.fromProject(project));
        continue;
      }
      final artist = artistById(id);
      if (artist != null) {
        result.add(CatalogEntry.fromArtist(artist));
        continue;
      }
      final space = spaceById(id);
      if (space != null) result.add(CatalogEntry.fromSpace(space));
    }
    return result;
  }

  List<CatalogEntry> entriesForCategory(String categoryId) {
    final result = <CatalogEntry>[
      ..._media
          .where((item) => item.categoryId == categoryId)
          .map(CatalogEntry.fromMedia),
      ..._projects
          .where((item) => item.categoryId == categoryId)
          .map(CatalogEntry.fromProject),
      ..._entities
          .where((item) => item.categoryId == categoryId)
          .map(CatalogEntry.fromEntity),
      ..._artists
          .where((item) => item.categoryId == categoryId)
          .map(CatalogEntry.fromArtist),
      ..._spaces
          .where((item) => item.categoryId == categoryId)
          .map(CatalogEntry.fromSpace),
      ..._events
          .where((item) => item.categoryId == categoryId)
          .map(CatalogEntry.fromEvent),
    ];
    return result;
  }

  List<CatalogEntry> get allEntries => [
    ..._media.map(CatalogEntry.fromMedia),
    ..._entities.map(CatalogEntry.fromEntity),
    ..._projects.map(CatalogEntry.fromProject),
    ..._artists.map(CatalogEntry.fromArtist),
    ..._spaces.map(CatalogEntry.fromSpace),
    ..._events.map(CatalogEntry.fromEvent),
  ];

  List<CatalogEntry> searchEntries(
    String query, {
    String? categoryId,
    ContentType? type,
  }) {
    final normalizedQuery = _normalize(query);
    return allEntries.where((entry) {
      if (categoryId != null) {
        final categoryMatches = _entryCategoryId(entry) == categoryId;
        if (!categoryMatches) return false;
      }
      if (type != null && entry.type != type) return false;
      if (normalizedQuery.isEmpty) return true;
      final haystack = _normalize(
        '${entry.title} ${entry.subtitle ?? ''} '
        '${entry.description ?? ''} ${entry.badge ?? ''}',
      );
      return haystack.contains(normalizedQuery);
    }).toList();
  }

  String? _entryCategoryId(CatalogEntry entry) {
    return switch (entry.type) {
      ContentType.media => mediaById(entry.id)?.categoryId,
      ContentType.entity => entityById(entry.id)?.categoryId,
      ContentType.project => projectById(entry.id)?.categoryId,
      ContentType.artist => artistById(entry.id)?.categoryId,
      ContentType.space => spaceById(entry.id)?.categoryId,
      ContentType.event => eventById(entry.id)?.categoryId,
    };
  }

  String _normalize(String value) {
    const withAccent = 'áàâãäéèêëíìîïóòôõöúùûüç';
    const withoutAccent = 'aaaaaeeeeiiiiooooouuuuc';
    var text = value.toLowerCase();
    for (var i = 0; i < withAccent.length; i++) {
      text = text.replaceAll(withAccent[i], withoutAccent[i]);
    }
    return text;
  }

  int? progressFor(String mediaId) {
    return _progressCache[mediaId];
  }

  final Map<String, int> _progressCache = {};

  Future<int?> loadProgress(String mediaId) async {
    final id = _auth.profile?.id;
    if (id == null) return null;
    try {
      final position = await _repository.fetchProgress(
        userId: id,
        mediaId: mediaId,
      );
      if (position != null) _progressCache[mediaId] = position;
      return position;
    } catch (error) {
      debugPrint('Falha ao carregar progresso: $error');
      return null;
    }
  }

  Future<void> saveProgress({
    required String mediaId,
    required int positionSeconds,
    required int durationSeconds,
  }) async {
    final id = _auth.profile?.id;
    if (id == null) return;
    _progressCache[mediaId] = positionSeconds;
    try {
      await _repository.saveProgress(
        userId: id,
        mediaId: mediaId,
        positionSeconds: positionSeconds,
        durationSeconds: durationSeconds,
      );
    } catch (error) {
      debugPrint('Falha ao salvar progresso: $error');
    }
  }

  Future<void> submitReport({
    required ContentType contentType,
    required String contentId,
    required String reason,
  }) async {
    final profile = _auth.profile;
    final userId = profile?.id ?? 'anon';
    final contentKey = 'report:${contentType.wire}:$contentId:$userId';
    final userKey = 'report:user:$userId';
    final contentAllowed = appRateLimiter.tryConsume(
      contentKey,
      maxAttempts: 3,
      window: const Duration(minutes: 10),
    );
    final userAllowed = appRateLimiter.tryConsume(
      userKey,
      maxAttempts: 10,
      window: const Duration(minutes: 10),
    );
    if (!contentAllowed || !userAllowed) {
      throw const RateLimitException(
        'Muitas denuncias em pouco tempo. Aguarde alguns minutos.',
      );
    }
    await _repository.submitReport(
      ContentReport(
        id: '',
        contentType: contentType,
        contentId: contentId,
        reason: reason,
        reporterId: profile?.id,
      ),
    );
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }
}
