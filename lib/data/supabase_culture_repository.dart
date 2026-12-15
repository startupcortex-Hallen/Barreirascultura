import 'package:supabase_flutter/supabase_flutter.dart';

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
import 'supabase_service.dart';

class SupabaseCultureRepository implements CultureRepository {
  SupabaseClient get _client => SupabaseService.instance.client;

  List<Map<String, dynamic>> _toRows(dynamic data) {
    if (data is List) {
      return data
          .whereType<Map>()
          .map((row) => Map<String, dynamic>.from(row))
          .toList();
    }
    return const [];
  }

  String _searchTerm(String query) {
    final cleaned = query
        .trim()
        .replaceAll(RegExp(r'[,%()*:"\\]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return cleaned.length > 80 ? cleaned.substring(0, 80) : cleaned;
  }

  @override
  Future<List<CulturalCategory>> fetchCategories({
    bool includeInactive = false,
  }) async {
    var request = _client.from('categories').select();
    if (!includeInactive) request = request.eq('active', true);
    final data = await request.order('display_order', ascending: true);
    return _toRows(data).map(CulturalCategory.fromJson).toList();
  }

  @override
  Future<List<HomeSection>> fetchHomeSections({
    bool includeInactive = false,
  }) async {
    var request = _client.from('home_sections').select();
    if (!includeInactive) request = request.eq('active', true);
    final data = await request.order('display_order', ascending: true);
    return _toRows(data).map(HomeSection.fromJson).toList();
  }

  @override
  Future<List<HomeBanner>> fetchHomeBanners({
    bool includeInactive = false,
  }) async {
    var request = _client.from('home_banners').select();
    if (!includeInactive) request = request.eq('active', true);
    final data = await request.order('display_order', ascending: true);
    return _toRows(data).map(HomeBanner.fromJson).toList();
  }

  @override
  Future<HomeBanner> saveHomeBanner(HomeBanner banner) async {
    final payload = banner.toJson();
    final row = banner.id.isEmpty
        ? await _insert('home_banners', payload)
        : await _update('home_banners', banner.id, payload);
    return HomeBanner.fromJson(row);
  }

  @override
  Future<void> deleteHomeBanner(String id) async {
    await _client.from('home_banners').delete().eq('id', id);
  }

  @override
  Future<List<CulturalCollection>> fetchCollections({
    bool includeInactive = false,
  }) async {
    var request = _client.from('collections').select();
    if (!includeInactive) request = request.eq('active', true);
    final data = await request.order('display_order', ascending: true);
    final collections = _toRows(data).map(CulturalCollection.fromJson).toList();
    final itemsData = await _client
        .from('collection_items')
        .select('collection_id, content_id')
        .order('display_order', ascending: true);
    final items = _toRows(itemsData);
    return collections.map((collection) {
      final ids = items
          .where((item) => item['collection_id'] == collection.id)
          .map((item) => item['content_id']?.toString() ?? '')
          .where((id) => id.isNotEmpty)
          .toList();
      return collection.copyWith(itemIds: ids);
    }).toList();
  }

  @override
  Future<List<CulturalEntity>> fetchEntities({
    String? categoryId,
    String? query,
    String? createdBy,
    bool includePending = false,
  }) async {
    var request = _client.from('entities').select('*, categories(name)');
    if (!includePending) {
      request = request.eq('status', ContentStatus.approved.wire);
    }
    if (categoryId != null && categoryId.isNotEmpty) {
      request = request.eq('category_id', categoryId);
    }
    if (createdBy != null && createdBy.isNotEmpty) {
      request = request.eq('created_by', createdBy);
    }
    final term = query == null ? '' : _searchTerm(query);
    if (term.isNotEmpty) {
      request = request.or(
        'name.ilike.%$term%,description.ilike.%$term%,'
        'history.ilike.%$term%,neighborhood.ilike.%$term%',
      );
    }
    final data = await request.order('name', ascending: true);
    return _toRows(data).map(CulturalEntity.fromJson).toList();
  }

  @override
  Future<List<CulturalArtist>> fetchArtists({
    String? categoryId,
    String? query,
    String? createdBy,
    bool includePending = false,
  }) async {
    var request = _client.from('artists').select('*, categories(name)');
    if (!includePending) {
      request = request.eq('status', ContentStatus.approved.wire);
    }
    if (categoryId != null && categoryId.isNotEmpty) {
      request = request.eq('category_id', categoryId);
    }
    if (createdBy != null && createdBy.isNotEmpty) {
      request = request.eq('created_by', createdBy);
    }
    final term = query == null ? '' : _searchTerm(query);
    if (term.isNotEmpty) {
      request = request.or(
        'name.ilike.%$term%,artistic_name.ilike.%$term%,'
        'biography.ilike.%$term%',
      );
    }
    final data = await request.order('name', ascending: true);
    return _toRows(data).map(CulturalArtist.fromJson).toList();
  }

  @override
  Future<List<CulturalProject>> fetchProjects({
    String? categoryId,
    String? query,
    String? createdBy,
    bool includePending = false,
  }) async {
    var request = _client
        .from('projects')
        .select('*, categories(name), entities(name)');
    if (!includePending) {
      request = request.eq('status', ContentStatus.approved.wire);
    }
    if (categoryId != null && categoryId.isNotEmpty) {
      request = request.eq('category_id', categoryId);
    }
    if (createdBy != null && createdBy.isNotEmpty) {
      request = request.eq('created_by', createdBy);
    }
    final term = query == null ? '' : _searchTerm(query);
    if (term.isNotEmpty) {
      request = request.or(
        'title.ilike.%$term%,description.ilike.%$term%,'
        'objectives.ilike.%$term%,location.ilike.%$term%',
      );
    }
    final data = await request.order('title', ascending: true);
    return _toRows(data).map(CulturalProject.fromJson).toList();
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
    var request = _client
        .from('media')
        .select(
          '*, categories(name), entities(name), projects(title), '
          'events(title), artists(name, artistic_name)',
        );
    if (!includePending) {
      request = request.eq('status', ContentStatus.approved.wire);
    }
    if (!includePending) request = request.eq('visibility', 'public');
    if (categoryId != null && categoryId.isNotEmpty) {
      request = request.eq('category_id', categoryId);
    }
    if (kind != null) request = request.eq('kind', kind.wire);
    if (createdBy != null && createdBy.isNotEmpty) {
      request = request.eq('created_by', createdBy);
    }
    if (featuredOnly) request = request.eq('featured', true);
    final term = query == null ? '' : _searchTerm(query);
    if (term.isNotEmpty) {
      request = request.or(
        'title.ilike.%$term%,description.ilike.%$term%,'
        'author.ilike.%$term%',
      );
    }
    final data = await request.order('display_order', ascending: true);
    return _toRows(data).map(MediaItem.fromJson).toList();
  }

  @override
  Future<List<CulturalSpace>> fetchSpaces({
    String? categoryId,
    String? query,
    String? createdBy,
    bool includePending = false,
  }) async {
    var request = _client.from('cultural_spaces').select('*, categories(name)');
    if (!includePending) {
      request = request.eq('status', ContentStatus.approved.wire);
    }
    if (categoryId != null && categoryId.isNotEmpty) {
      request = request.eq('category_id', categoryId);
    }
    if (createdBy != null && createdBy.isNotEmpty) {
      request = request.eq('created_by', createdBy);
    }
    final term = query == null ? '' : _searchTerm(query);
    if (term.isNotEmpty) {
      request = request.or(
        'name.ilike.%$term%,description.ilike.%$term%,'
        'address.ilike.%$term%,neighborhood.ilike.%$term%',
      );
    }
    final data = await request.order('name', ascending: true);
    return _toRows(data).map(CulturalSpace.fromJson).toList();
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
    var request = _client
        .from('events')
        .select('*, categories(name), entities(name), projects(title)');
    if (!includePending) {
      request = request.eq('status', ContentStatus.approved.wire);
    }
    if (categoryId != null && categoryId.isNotEmpty) {
      request = request.eq('category_id', categoryId);
    }
    if (entityId != null && entityId.isNotEmpty) {
      request = request.eq('entity_id', entityId);
    }
    if (projectId != null && projectId.isNotEmpty) {
      request = request.eq('project_id', projectId);
    }
    if (createdBy != null && createdBy.isNotEmpty) {
      request = request.eq('created_by', createdBy);
    }
    final term = query == null ? '' : _searchTerm(query);
    if (term.isNotEmpty) {
      request = request.or(
        'title.ilike.%$term%,description.ilike.%$term%,'
        'location.ilike.%$term%,neighborhood.ilike.%$term%',
      );
    }
    final data = await request.order('start_at', ascending: false);
    final events = _toRows(data).map(CulturalEvent.fromJson).toList()
      ..sort((a, b) {
        final aDate = a.startAt ?? a.endAt;
        final bDate = b.startAt ?? b.endAt;
        if (aDate == null && bDate == null) return a.title.compareTo(b.title);
        if (aDate == null) return 1;
        if (bDate == null) return -1;
        return bDate.compareTo(aDate);
      });
    return events;
  }

  @override
  Future<MediaItem?> fetchMediaById(String id) async {
    final data = await _client
        .from('media')
        .select(
          '*, categories(name), entities(name), projects(title), '
          'events(title), artists(name, artistic_name)',
        )
        .eq('id', id)
        .maybeSingle();
    if (data == null) return null;
    return MediaItem.fromJson(Map<String, dynamic>.from(data));
  }

  @override
  Future<Set<String>> fetchFavoriteIds(String userId) async {
    final data = await _client
        .from('favorites')
        .select('media_id')
        .eq('user_id', userId);
    return _toRows(data)
        .map((row) => row['media_id']?.toString() ?? '')
        .where((id) => id.isNotEmpty)
        .toSet();
  }

  @override
  Future<void> setFavorite({
    required String userId,
    required String mediaId,
    required bool favorite,
  }) async {
    if (favorite) {
      await _client.from('favorites').upsert({
        'user_id': userId,
        'media_id': mediaId,
      }, onConflict: 'user_id,media_id');
    } else {
      await _client
          .from('favorites')
          .delete()
          .eq('user_id', userId)
          .eq('media_id', mediaId);
    }
  }

  @override
  Future<int?> fetchProgress({
    required String userId,
    required String mediaId,
  }) async {
    final data = await _client
        .from('watch_progress')
        .select('position_seconds')
        .eq('user_id', userId)
        .eq('media_id', mediaId)
        .maybeSingle();
    if (data == null) return null;
    return (data['position_seconds'] as num?)?.toInt();
  }

  @override
  Future<void> saveProgress({
    required String userId,
    required String mediaId,
    required int positionSeconds,
    required int durationSeconds,
  }) async {
    await _client.from('watch_progress').upsert({
      'user_id': userId,
      'media_id': mediaId,
      'position_seconds': positionSeconds,
      'duration_seconds': durationSeconds,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'user_id,media_id');
  }

  Future<Map<String, dynamic>> _insert(
    String table,
    Map<String, dynamic> payload,
  ) async {
    final data = await _client.from(table).insert(payload).select().single();
    return Map<String, dynamic>.from(data);
  }

  Future<Map<String, dynamic>> _update(
    String table,
    String id,
    Map<String, dynamic> payload,
  ) async {
    final data = await _client
        .from(table)
        .update(payload)
        .eq('id', id)
        .select()
        .single();
    return Map<String, dynamic>.from(data);
  }

  @override
  Future<CulturalCategory> saveCategory(CulturalCategory category) async {
    final payload = category.toJson();
    final row = category.id.isEmpty
        ? await _insert('categories', payload)
        : await _update('categories', category.id, payload);
    return CulturalCategory.fromJson(row);
  }

  @override
  Future<CulturalEntity> saveEntity(CulturalEntity entity) async {
    final payload = entity.toJson()..remove('category_name');
    final row = entity.id.isEmpty
        ? await _insert('entities', payload)
        : await _update('entities', entity.id, payload);
    return CulturalEntity.fromJson(row);
  }

  @override
  Future<CulturalArtist> saveArtist(CulturalArtist artist) async {
    final payload = artist.toJson()..remove('category_name');
    final row = artist.id.isEmpty
        ? await _insert('artists', payload)
        : await _update('artists', artist.id, payload);
    return CulturalArtist.fromJson(row);
  }

  @override
  Future<CulturalProject> saveProject(CulturalProject project) async {
    final payload = project.toJson()
      ..remove('category_name')
      ..remove('entity_name');
    final row = project.id.isEmpty
        ? await _insert('projects', payload)
        : await _update('projects', project.id, payload);
    return CulturalProject.fromJson(row);
  }

  @override
  Future<MediaItem> saveMedia(MediaItem media) async {
    final payload = media.toJson()
      ..remove('category_name')
      ..remove('entity_name')
      ..remove('project_name')
      ..remove('event_name')
      ..remove('artist_name');
    final row = media.id.isEmpty
        ? await _insert('media', payload)
        : await _update('media', media.id, payload);
    return MediaItem.fromJson(row);
  }

  @override
  Future<CulturalSpace> saveSpace(CulturalSpace space) async {
    final payload = space.toJson()..remove('category_name');
    final row = space.id.isEmpty
        ? await _insert('cultural_spaces', payload)
        : await _update('cultural_spaces', space.id, payload);
    return CulturalSpace.fromJson(row);
  }

  @override
  Future<CulturalEvent> saveEvent(CulturalEvent event) async {
    final payload = event.toJson()
      ..remove('category_name')
      ..remove('entity_name')
      ..remove('project_name');
    final row = event.id.isEmpty
        ? await _insert('events', payload)
        : await _update('events', event.id, payload);
    return CulturalEvent.fromJson(row);
  }

  @override
  Future<HomeSection> saveHomeSection(HomeSection section) async {
    final payload = section.toJson();
    final row = section.id.isEmpty
        ? await _insert('home_sections', payload)
        : await _update('home_sections', section.id, payload);
    return HomeSection.fromJson(row);
  }

  @override
  Future<CulturalCollection> saveCollection(
    CulturalCollection collection,
  ) async {
    final payload = collection.toJson();
    final row = collection.id.isEmpty
        ? await _insert('collections', payload)
        : await _update('collections', collection.id, payload);
    final saved = CulturalCollection.fromJson(row);
    await _client
        .from('collection_items')
        .delete()
        .eq('collection_id', saved.id);
    if (collection.itemIds.isNotEmpty) {
      final items = collection.itemIds
          .map(
            (id) => {
              'collection_id': saved.id,
              'content_type': ContentType.media.wire,
              'content_id': id,
            },
          )
          .toList();
      await _client.from('collection_items').insert(items);
    }
    return saved.copyWith(itemIds: collection.itemIds);
  }

  String _tableFor(ContentType type) => switch (type) {
    ContentType.media => 'media',
    ContentType.entity => 'entities',
    ContentType.project => 'projects',
    ContentType.artist => 'artists',
    ContentType.space => 'cultural_spaces',
    ContentType.event => 'events',
  };

  @override
  Future<void> deleteContent(ContentType type, String id) async {
    await _client.from(_tableFor(type)).delete().eq('id', id);
  }

  @override
  Future<void> updateContentStatus({
    required ContentType type,
    required String id,
    required ContentStatus status,
    required String moderatorId,
    String? reason,
  }) async {
    await _client
        .from(_tableFor(type))
        .update({
          'status': status.wire,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', id);
    await _client.from('moderation_logs').insert({
      'moderator_id': moderatorId,
      'content_type': type.wire,
      'content_id': id,
      'action': status.wire,
      'reason': reason,
    });
  }

  @override
  Future<List<ModerationLog>> fetchModerationLogs({int limit = 50}) async {
    final data = await _client
        .from('moderation_logs')
        .select()
        .order('created_at', ascending: false)
        .limit(limit);
    return _toRows(data).map(ModerationLog.fromJson).toList();
  }

  @override
  Future<void> submitReport(ContentReport report) async {
    await _client.from('reports').insert(report.toJson());
  }

  @override
  Future<List<UserProfile>> fetchProfiles() async {
    final data = await _client
        .from('profiles')
        .select()
        .order('full_name', ascending: true);
    return _toRows(data).map(UserProfile.fromJson).toList();
  }

  @override
  Future<void> updateUserRole(String userId, UserRole role) async {
    await _client.from('profiles').update({'role': role.wire}).eq('id', userId);
  }
}
