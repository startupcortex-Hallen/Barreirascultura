import 'package:flutter/foundation.dart';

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
import '../models/profile.dart';
import 'auth_provider.dart';
import 'catalog_provider.dart';

class AdminProvider extends ChangeNotifier {
  AdminProvider(this._repository, this._auth, this._catalog);

  final CultureRepository _repository;
  final AuthProvider _auth;
  final CatalogProvider _catalog;

  List<CulturalCategory> _categories = [];
  List<HomeSection> _homeSections = [];
  List<HomeBanner> _homeBanners = [];
  List<CulturalCollection> _collections = [];
  List<CulturalEntity> _entities = [];
  List<CulturalArtist> _artists = [];
  List<CulturalProject> _projects = [];
  List<MediaItem> _media = [];
  List<CulturalSpace> _spaces = [];
  List<CulturalEvent> _events = [];
  List<UserProfile> _profiles = [];
  List<ModerationLog> _logs = [];

  bool _loading = false;
  bool _saving = false;
  String? _error;

  List<CulturalCategory> get categories => _categories;
  List<HomeSection> get homeSections => _homeSections;
  List<HomeBanner> get homeBanners => _homeBanners;
  List<CulturalCollection> get collections => _collections;
  List<CulturalEntity> get entities => _entities;
  List<CulturalArtist> get artists => _artists;
  List<CulturalProject> get projects => _projects;
  List<MediaItem> get media => _media;
  List<CulturalSpace> get spaces => _spaces;
  List<CulturalEvent> get events => _events;
  List<UserProfile> get profiles => _profiles;
  List<ModerationLog> get logs => _logs;
  bool get loading => _loading;
  bool get saving => _saving;
  String? get error => _error;

  List<CatalogEntry> get pendingEntries => [
    ..._media
        .where((item) => item.status == ContentStatus.pending)
        .map(CatalogEntry.fromMedia),
    ..._entities
        .where((item) => item.status == ContentStatus.pending)
        .map(CatalogEntry.fromEntity),
    ..._projects
        .where((item) => item.status == ContentStatus.pending)
        .map(CatalogEntry.fromProject),
    ..._artists
        .where((item) => item.status == ContentStatus.pending)
        .map(CatalogEntry.fromArtist),
    ..._spaces
        .where((item) => item.status == ContentStatus.pending)
        .map(CatalogEntry.fromSpace),
    ..._events
        .where((item) => item.status == ContentStatus.pending)
        .map(CatalogEntry.fromEvent),
  ];

  int get pendingCount => pendingEntries.length;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final results = await Future.wait<dynamic>([
        _repository.fetchCategories(includeInactive: true),
        _repository.fetchHomeSections(includeInactive: true),
        _repository.fetchHomeBanners(includeInactive: true),
        _repository.fetchCollections(includeInactive: true),
        _repository.fetchEntities(includePending: true),
        _repository.fetchArtists(includePending: true),
        _repository.fetchProjects(includePending: true),
        _repository.fetchMedia(includePending: true),
        _repository.fetchSpaces(includePending: true),
        _repository.fetchEvents(includePending: true),
      ]);
      _categories = (results[0] as List).cast<CulturalCategory>();
      _homeSections = (results[1] as List).cast<HomeSection>();
      _homeBanners = (results[2] as List).cast<HomeBanner>();
      _collections = (results[3] as List).cast<CulturalCollection>();
      _entities = (results[4] as List).cast<CulturalEntity>();
      _artists = (results[5] as List).cast<CulturalArtist>();
      _projects = (results[6] as List).cast<CulturalProject>();
      _media = (results[7] as List).cast<MediaItem>();
      _spaces = (results[8] as List).cast<CulturalSpace>();
      _events = (results[9] as List).cast<CulturalEvent>();
      if (_auth.isAdmin) {
        try {
          _profiles = await _repository.fetchProfiles();
        } catch (error) {
          debugPrint('Falha ao carregar perfis: $error');
        }
      }
      try {
        _logs = await _repository.fetchModerationLogs();
      } catch (error) {
        debugPrint('Falha ao carregar logs: $error');
      }
    } catch (error) {
      _error = 'Nao foi possivel carregar o painel administrativo.';
      debugPrint('Erro no painel admin: $error');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> _afterMutation() async {
    await load();
    await _catalog.refresh();
    notifyListeners();
  }

  Future<bool> updateStatus(
    ContentType type,
    String id,
    ContentStatus status, {
    String? reason,
  }) async {
    final profile = _auth.profile;
    if (profile == null || !profile.canModerate) return false;
    try {
      await _repository.updateContentStatus(
        type: type,
        id: id,
        status: status,
        moderatorId: profile.id,
        reason: reason,
      );
      await _afterMutation();
      return true;
    } catch (error) {
      _error = 'Nao foi possivel alterar o status deste conteudo.';
      debugPrint('Erro ao moderar: $error');
      notifyListeners();
      return false;
    }
  }

  Future<bool> delete(ContentType type, String id) async {
    if (!_auth.isAdmin && !_auth.canModerate) return false;
    try {
      await _repository.deleteContent(type, id);
      await _afterMutation();
      return true;
    } catch (error) {
      _error = 'Nao foi possivel excluir este conteudo.';
      debugPrint('Erro ao excluir: $error');
      notifyListeners();
      return false;
    }
  }

  Future<CulturalCategory?> saveCategory(CulturalCategory category) async {
    return _guard(() async {
      final saved = await _repository.saveCategory(category);
      await _afterMutation();
      return saved;
    });
  }

  Future<CulturalEntity?> saveEntity(CulturalEntity entity) async {
    return _guard(() async {
      final saved = await _repository.saveEntity(entity);
      await _afterMutation();
      return saved;
    });
  }

  Future<CulturalArtist?> saveArtist(CulturalArtist artist) async {
    return _guard(() async {
      final saved = await _repository.saveArtist(artist);
      await _afterMutation();
      return saved;
    });
  }

  Future<CulturalProject?> saveProject(CulturalProject project) async {
    return _guard(() async {
      final saved = await _repository.saveProject(project);
      await _afterMutation();
      return saved;
    });
  }

  Future<MediaItem?> saveMedia(MediaItem media) async {
    return _guard(() async {
      final saved = await _repository.saveMedia(media);
      await _afterMutation();
      return saved;
    });
  }

  Future<CulturalSpace?> saveSpace(CulturalSpace space) async {
    return _guard(() async {
      final saved = await _repository.saveSpace(space);
      await _afterMutation();
      return saved;
    });
  }

  Future<CulturalEvent?> saveEvent(CulturalEvent event) async {
    return _guard(() async {
      final saved = await _repository.saveEvent(event);
      await _afterMutation();
      return saved;
    });
  }

  Future<HomeSection?> saveHomeSection(HomeSection section) async {
    return _guard(() async {
      final saved = await _repository.saveHomeSection(section);
      await _afterMutation();
      return saved;
    });
  }

  Future<HomeBanner?> saveHomeBanner(HomeBanner banner) async {
    return _guard(() async {
      final saved = await _repository.saveHomeBanner(banner);
      await _afterMutation();
      return saved;
    });
  }

  Future<bool> deleteHomeBanner(String id) async {
    try {
      await _repository.deleteHomeBanner(id);
      await _afterMutation();
      return true;
    } catch (error) {
      _error = 'Nao foi possivel excluir este banner.';
      debugPrint('Erro ao excluir banner: $error');
      notifyListeners();
      return false;
    }
  }

  Future<CulturalCollection?> saveCollection(
    CulturalCollection collection,
  ) async {
    return _guard(() async {
      final saved = await _repository.saveCollection(collection);
      await _afterMutation();
      return saved;
    });
  }

  Future<void> updateUserRole(String userId, UserRole role) async {
    if (!_auth.isAdmin) return;
    await _repository.updateUserRole(userId, role);
    await load();
  }

  Future<T?> _guard<T>(Future<T> Function() action) async {
    _saving = true;
    _error = null;
    notifyListeners();
    try {
      return await action();
    } catch (error) {
      _error = 'Nao foi possivel salvar. Confira os campos e tente novamente.';
      debugPrint('Erro ao salvar no admin: $error');
      return null;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
