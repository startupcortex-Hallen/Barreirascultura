import 'enums.dart';
import 'model_parsing.dart';

class CulturalProject {
  const CulturalProject({
    required this.id,
    required this.title,
    this.slug = '',
    this.description = '',
    this.objectives = '',
    this.categoryId,
    this.categoryName,
    this.entityId,
    this.entityName,
    this.coverUrl,
    this.imageCredit,
    this.imageSourceUrl,
    this.location,
    this.neighborhood,
    this.latitude,
    this.longitude,
    this.startDate,
    this.endDate,
    this.collaborators = const [],
    this.status = ContentStatus.pending,
    this.createdBy,
    this.createdAt,
  });

  final String id;
  final String title;
  final String slug;
  final String description;
  final String objectives;
  final String? categoryId;
  final String? categoryName;
  final String? entityId;
  final String? entityName;
  final String? coverUrl;
  final String? imageCredit;
  final String? imageSourceUrl;
  final String? location;
  final String? neighborhood;
  final double? latitude;
  final double? longitude;
  final DateTime? startDate;
  final DateTime? endDate;
  final List<String> collaborators;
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

    final start = fmt(startDate);
    final end = fmt(endDate);
    if (start.isEmpty && end.isEmpty) return 'Periodo nao informado';
    if (start.isNotEmpty && end.isNotEmpty) return '$start a $end';
    if (start.isNotEmpty) return 'Desde $start';
    return 'Ate $end';
  }

  factory CulturalProject.fromJson(Map<String, dynamic> json) {
    final category = parseMap(json['categories']);
    final entity = parseMap(json['entities']);
    return CulturalProject(
      id: json['id']?.toString() ?? '',
      title: parseText(json['title']) ?? 'Projeto cultural',
      slug: parseText(json['slug']) ?? '',
      description: parseText(json['description']) ?? '',
      objectives: parseText(json['objectives']) ?? '',
      categoryId:
          parseText(json['category_id']) ?? parseText(category?['id']),
      categoryName:
          parseText(json['category_name']) ?? parseText(category?['name']),
      entityId: parseText(json['entity_id']) ?? parseText(entity?['id']),
      entityName:
          parseText(json['entity_name']) ?? parseText(entity?['name']),
      coverUrl: parseText(json['cover_url']),
      imageCredit: parseText(json['image_credit']),
      imageSourceUrl: parseText(json['image_source_url']),
      location: parseText(json['location']),
      neighborhood: parseText(json['neighborhood']),
      latitude: parseDouble(json['latitude']),
      longitude: parseDouble(json['longitude']),
      startDate: parseDateTime(json['start_date']),
      endDate: parseDateTime(json['end_date']),
      collaborators: parseStringList(json['collaborators']),
      status: ContentStatus.fromWire(json['status']),
      createdBy: parseText(json['created_by']),
      createdAt: parseDateTime(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'slug': slug,
    'description': description,
    'objectives': objectives,
    'category_id': categoryId,
    'entity_id': entityId,
    'cover_url': coverUrl,
    'image_credit': imageCredit,
    'image_source_url': imageSourceUrl,
    'location': location,
    'neighborhood': neighborhood,
    'latitude': latitude,
    'longitude': longitude,
    'start_date': startDate?.toIso8601String().split('T').first,
    'end_date': endDate?.toIso8601String().split('T').first,
    'collaborators': collaborators,
    'status': status.wire,
    'created_by': createdBy,
  };

  CulturalProject copyWith({
    String? id,
    String? title,
    String? slug,
    String? description,
    String? objectives,
    String? categoryId,
    String? categoryName,
    String? entityId,
    String? entityName,
    String? coverUrl,
    String? imageCredit,
    String? imageSourceUrl,
    String? location,
    String? neighborhood,
    double? latitude,
    double? longitude,
    DateTime? startDate,
    DateTime? endDate,
    List<String>? collaborators,
    ContentStatus? status,
    String? createdBy,
    DateTime? createdAt,
  }) {
    return CulturalProject(
      id: id ?? this.id,
      title: title ?? this.title,
      slug: slug ?? this.slug,
      description: description ?? this.description,
      objectives: objectives ?? this.objectives,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      entityId: entityId ?? this.entityId,
      entityName: entityName ?? this.entityName,
      coverUrl: coverUrl ?? this.coverUrl,
      imageCredit: imageCredit ?? this.imageCredit,
      imageSourceUrl: imageSourceUrl ?? this.imageSourceUrl,
      location: location ?? this.location,
      neighborhood: neighborhood ?? this.neighborhood,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      collaborators: collaborators ?? this.collaborators,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
