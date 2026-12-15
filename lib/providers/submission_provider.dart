import 'package:flutter/foundation.dart';

import '../core/security/rate_limiter.dart';
import '../data/culture_repository.dart';
import '../models/artist.dart';
import '../models/catalog_entry.dart';
import '../models/cultural_entity.dart';
import '../models/cultural_event.dart';
import '../models/cultural_project.dart';
import '../models/cultural_space.dart';
import '../models/enums.dart';
import '../models/media_item.dart';
import 'auth_provider.dart';
import 'catalog_provider.dart';

class SubmissionProvider extends ChangeNotifier {
  SubmissionProvider(this._repository, this._auth, this._catalog);

  final CultureRepository _repository;
  final AuthProvider _auth;
  final CatalogProvider _catalog;

  List<CulturalEntity> _entities = [];
  List<CulturalProject> _projects = [];
  List<MediaItem> _media = [];
  List<CulturalSpace> _spaces = [];
  List<CulturalEvent> _events = [];
  List<CulturalArtist> _artists = [];
  bool _loading = false;
  bool _saving = false;
  String? _error;

  List<CulturalEntity> get entities => _entities;
  List<CulturalProject> get projects => _projects;
  List<MediaItem> get media => _media;
  List<CulturalSpace> get spaces => _spaces;
  List<CulturalEvent> get events => _events;
  List<CulturalArtist> get artists => _artists;
  bool get loading => _loading;
  bool get saving => _saving;
  String? get error => _error;

  List<CatalogEntry> get myEntries => [
    ..._media.map(CatalogEntry.fromMedia),
    ..._entities.map(CatalogEntry.fromEntity),
    ..._projects.map(CatalogEntry.fromProject),
    ..._artists.map(CatalogEntry.fromArtist),
    ..._spaces.map(CatalogEntry.fromSpace),
    ..._events.map(CatalogEntry.fromEvent),
  ];

  Future<void> loadMine() async {
    final profile = _auth.profile;
    if (profile == null) {
      _entities = [];
      _projects = [];
      _media = [];
      _spaces = [];
      _events = [];
      _artists = [];
      notifyListeners();
      return;
    }
    _loading = true;
    notifyListeners();
    try {
      final results = await Future.wait<dynamic>([
        _repository.fetchEntities(createdBy: profile.id, includePending: true),
        _repository.fetchProjects(createdBy: profile.id, includePending: true),
        _repository.fetchMedia(createdBy: profile.id, includePending: true),
        _repository.fetchSpaces(createdBy: profile.id, includePending: true),
        _repository.fetchArtists(createdBy: profile.id, includePending: true),
        _repository.fetchEvents(createdBy: profile.id, includePending: true),
      ]);
      _entities = (results[0] as List).cast<CulturalEntity>();
      _projects = (results[1] as List).cast<CulturalProject>();
      _media = (results[2] as List).cast<MediaItem>();
      _spaces = (results[3] as List).cast<CulturalSpace>();
      _artists = (results[4] as List).cast<CulturalArtist>();
      _events = (results[5] as List).cast<CulturalEvent>();
    } catch (error) {
      _error = 'Nao foi possivel carregar suas contribuicoes.';
      debugPrint('Erro ao carregar contribuicoes: $error');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  ContentStatus get _defaultStatus => ContentStatus.pending;

  Future<bool> submitEntity(CulturalEntity entity) async {
    return _save(() async {
      final profile = _auth.profile;
      if (profile == null) throw StateError('Entre para contribuir.');
      final value = entity.copyWith(
        createdBy: entity.createdBy ?? profile.id,
        status: profile.canModerate ? entity.status : _defaultStatus,
      );
      await _repository.saveEntity(value);
    });
  }

  Future<bool> submitProject(CulturalProject project) async {
    return _save(() async {
      final profile = _auth.profile;
      if (profile == null) throw StateError('Entre para contribuir.');
      final value = project.copyWith(
        createdBy: project.createdBy ?? profile.id,
        status: profile.canModerate ? project.status : _defaultStatus,
      );
      await _repository.saveProject(value);
    });
  }

  Future<bool> submitMedia(MediaItem media) async {
    return _save(() async {
      final profile = _auth.profile;
      if (profile == null) throw StateError('Entre para contribuir.');
      final value = media.copyWith(
        createdBy: media.createdBy ?? profile.id,
        status: profile.canModerate ? media.status : _defaultStatus,
      );
      await _repository.saveMedia(value);
    });
  }

  Future<bool> submitSpace(CulturalSpace space) async {
    return _save(() async {
      final profile = _auth.profile;
      if (profile == null) throw StateError('Entre para contribuir.');
      final value = space.copyWith(
        createdBy: space.createdBy ?? profile.id,
        status: profile.canModerate ? space.status : _defaultStatus,
      );
      await _repository.saveSpace(value);
    });
  }

  Future<bool> submitArtist(CulturalArtist artist) async {
    return _save(() async {
      final profile = _auth.profile;
      if (profile == null) throw StateError('Entre para contribuir.');
      final value = artist.copyWith(
        createdBy: artist.createdBy ?? profile.id,
        status: profile.canModerate ? artist.status : _defaultStatus,
      );
      await _repository.saveArtist(value);
    });
  }

  Future<bool> submitEvent(CulturalEvent event) async {
    return _save(() async {
      final profile = _auth.profile;
      if (profile == null) throw StateError('Entre para contribuir.');
      final value = event.copyWith(
        createdBy: event.createdBy ?? profile.id,
        status: profile.canModerate ? event.status : _defaultStatus,
      );
      await _repository.saveEvent(value);
    });
  }

  Future<bool> deleteOwnContent(ContentType type, String id) async {
    final profile = _auth.profile;
    if (profile == null || !profile.canContribute) return false;
    _saving = true;
    _error = null;
    notifyListeners();
    try {
      await _repository.deleteContent(type, id);
      await loadMine();
      await _catalog.refresh();
      return true;
    } catch (error) {
      _error = 'Nao foi possivel excluir esta contribuicao.';
      debugPrint('Erro ao excluir contribuicao: $error');
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  Future<bool> _save(Future<void> Function() action) async {
    final profile = _auth.profile;
    if (profile != null &&
        !appRateLimiter.tryConsume(
          'submit:${profile.id}',
          maxAttempts: 10,
          window: const Duration(minutes: 5),
        )) {
      _error = 'Muitos envios em pouco tempo. Aguarde alguns minutos.';
      notifyListeners();
      return false;
    }
    _saving = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      await loadMine();
      await _catalog.refresh();
      return true;
    } catch (error) {
      _error = 'Nao foi possivel enviar. Confira os dados e tente novamente.';
      debugPrint('Erro ao enviar contribuicao: $error');
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
