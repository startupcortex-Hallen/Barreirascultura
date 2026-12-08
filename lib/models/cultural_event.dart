import 'enums.dart';
import 'model_parsing.dart';

class CulturalEvent {
  const CulturalEvent({
    required this.id,
    required this.title,
    this.description = '',
    this.categoryId,
    this.categoryName,
    this.entityId,
    this.entityName,
    this.projectId,
    this.projectName,
    this.coverUrl,
    this.imageCredit,
    this.imageSourceUrl,
    this.sourceUrl,
    this.location,
    this.neighborhood,
    this.latitude,
    this.longitude,
    this.startAt,
    this.endAt,
    this.status = ContentStatus.pending,
    this.createdBy,
    this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final String? categoryId;
  final String? categoryName;
  final String? entityId;
  final String? entityName;
  final String? projectId;
  final String? projectName;
  final String? coverUrl;
  final String? imageCredit;
  final String? imageSourceUrl;
  final String? sourceUrl;
  final String? location;
  final String? neighborhood;
  final double? latitude;
  final double? longitude;
  final DateTime? startAt;
  final DateTime? endAt;
  final ContentStatus status;
  final String? createdBy;
  final DateTime? createdAt;

  bool get hasLocation => latitude != null && longitude != null;

  String get periodLabel {
    String fmt(DateTime? date) {
      if (date == null) return '';
      final local = date.toLocal();
      return '${local.day.toString().padLeft(2, '0')}/'
          '${local.month.toString().padLeft(2, '0')}/${local.year}';
    }

    final start = fmt(startAt);
    final end = fmt(endAt);
    if (start.isEmpty && end.isEmpty) return 'Data nao informada';
    if (start.isNotEmpty && end.isNotEmpty) {
      return start == end ? start : '$start a $end';
    }
    if (start.isNotEmpty) return start;
    return end;
  }

  String get yearLabel {
    final date = startAt ?? endAt;
    return date == null ? 'Temporada' : date.toLocal().year.toString();
  }

  factory CulturalEvent.fromJson(Map<String, dynamic> json) {
    final category = parseMap(json['categories']);
    final entity = parseMap(json['entities']);
    final project = parseMap(json['projects']);
    return CulturalEvent(
      id: json['id']?.toString() ?? '',
      title: parseText(json['title']) ?? 'Evento cultural',
      description: parseText(json['description']) ?? '',
      categoryId:
          parseText(json['category_id']) ?? parseText(category?['id']),
      categoryName:
          parseText(json['category_name']) ?? parseText(category?['name']),
      entityId: parseText(json['entity_id']) ?? parseText(entity?['id']),
      entityName:
          parseText(json['entity_name']) ?? parseText(entity?['name']),
      projectId: parseText(json['project_id']) ?? parseText(project?['id']),
      projectName:
          parseText(json['project_name']) ?? parseText(project?['title']),
      coverUrl: parseText(json['cover_url']),
      imageCredit: parseText(json['image_credit']),
      imageSourceUrl: parseText(json['image_source_url']),
      sourceUrl: parseText(json['source_url']),
      location: parseText(json['location']),
      neighborhood: parseText(json['neighborhood']),
      latitude: parseDouble(json['latitude']),
      longitude: parseDouble(json['longitude']),
      startAt: parseDateTime(json['start_at']),
      endAt: parseDateTime(json['end_at']),
      status: ContentStatus.fromWire(json['status']),
      createdBy: parseText(json['created_by']),
      createdAt: parseDateTime(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'category_id': categoryId,
        'entity_id': entityId,
        'project_id': projectId,
        'cover_url': coverUrl,
        'image_credit': imageCredit,
        'image_source_url': imageSourceUrl,
        'source_url': sourceUrl,
        'location': location,
        'neighborhood': neighborhood,
        'latitude': latitude,
        'longitude': longitude,
        'start_at': startAt?.toUtc().toIso8601String(),
        'end_at': endAt?.toUtc().toIso8601String(),
        'status': status.wire,
        'created_by': createdBy,
      };

  CulturalEvent copyWith({
    String? id,
    String? title,
    String? description,
    String? categoryId,
    String? categoryName,
    String? entityId,
    String? entityName,
    String? projectId,
    String? projectName,
    String? coverUrl,
    String? imageCredit,
    String? imageSourceUrl,
    String? sourceUrl,
    String? location,
    String? neighborhood,
    double? latitude,
    double? longitude,
    DateTime? startAt,
    DateTime? endAt,
    ContentStatus? status,
    String? createdBy,
    DateTime? createdAt,
  }) {
    return CulturalEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      entityId: entityId ?? this.entityId,
      entityName: entityName ?? this.entityName,
      projectId: projectId ?? this.projectId,
      projectName: projectName ?? this.projectName,
      coverUrl: coverUrl ?? this.coverUrl,
      imageCredit: imageCredit ?? this.imageCredit,
      imageSourceUrl: imageSourceUrl ?? this.imageSourceUrl,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      location: location ?? this.location,
      neighborhood: neighborhood ?? this.neighborhood,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
