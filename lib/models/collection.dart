import 'enums.dart';
import 'model_parsing.dart';

class CulturalCollection {
  const CulturalCollection({
    required this.id,
    required this.title,
    this.description = '',
    this.coverUrl,
    this.imageCredit,
    this.imageSourceUrl,
    this.type = CollectionType.rail,
    this.categoryId,
    this.displayOrder = 0,
    this.active = true,
    this.itemIds = const [],
  });

  final String id;
  final String title;
  final String description;
  final String? coverUrl;
  final String? imageCredit;
  final String? imageSourceUrl;
  final CollectionType type;
  final String? categoryId;
  final int displayOrder;
  final bool active;
  final List<String> itemIds;

  factory CulturalCollection.fromJson(Map<String, dynamic> json) {
    return CulturalCollection(
      id: json['id']?.toString() ?? '',
      title: parseText(json['title']) ?? 'Colecao',
      description: parseText(json['description']) ?? '',
      coverUrl: parseText(json['cover_url']),
      imageCredit: parseText(json['image_credit']),
      imageSourceUrl: parseText(json['image_source_url']),
      type: CollectionType.fromWire(json['collection_type']),
      categoryId: parseText(json['category_id']),
      displayOrder: parseInt(json['display_order']),
      active: parseBool(json['active'], fallback: true),
      itemIds: parseStringList(json['item_ids']),
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'cover_url': coverUrl,
    'image_credit': imageCredit,
    'image_source_url': imageSourceUrl,
    'collection_type': type.wire,
    'category_id': categoryId,
    'display_order': displayOrder,
    'active': active,
  };

  CulturalCollection copyWith({
    String? id,
    String? title,
    String? description,
    String? coverUrl,
    String? imageCredit,
    String? imageSourceUrl,
    CollectionType? type,
    String? categoryId,
    int? displayOrder,
    bool? active,
    List<String>? itemIds,
  }) {
    return CulturalCollection(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      coverUrl: coverUrl ?? this.coverUrl,
      imageCredit: imageCredit ?? this.imageCredit,
      imageSourceUrl: imageSourceUrl ?? this.imageSourceUrl,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      displayOrder: displayOrder ?? this.displayOrder,
      active: active ?? this.active,
      itemIds: itemIds ?? this.itemIds,
    );
  }
}

class HomeSection {
  const HomeSection({
    required this.id,
    required this.title,
    this.subtitle,
    this.type = HomeSectionType.mediaRail,
    this.categoryId,
    this.collectionId,
    this.coverUrl,
    this.displayOrder = 0,
    this.active = true,
    this.maxItems = 12,
  });

  final String id;
  final String title;
  final String? subtitle;
  final HomeSectionType type;
  final String? categoryId;
  final String? collectionId;
  final String? coverUrl;
  final int displayOrder;
  final bool active;
  final int maxItems;

  factory HomeSection.fromJson(Map<String, dynamic> json) {
    return HomeSection(
      id: json['id']?.toString() ?? '',
      title: parseText(json['title']) ?? 'Destaques',
      subtitle: parseText(json['subtitle']),
      type: HomeSectionType.fromWire(json['section_type']),
      categoryId: parseText(json['category_id']),
      collectionId: parseText(json['collection_id']),
      coverUrl: parseText(json['cover_url']),
      displayOrder: parseInt(json['display_order']),
      active: parseBool(json['active'], fallback: true),
      maxItems: parseInt(json['max_items'], fallback: 12),
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'subtitle': subtitle,
    'section_type': type.wire,
    'category_id': categoryId,
    'collection_id': collectionId,
    'cover_url': coverUrl,
    'display_order': displayOrder,
    'active': active,
    'max_items': maxItems,
  };

  HomeSection copyWith({
    String? id,
    String? title,
    String? subtitle,
    HomeSectionType? type,
    String? categoryId,
    String? collectionId,
    String? coverUrl,
    int? displayOrder,
    bool? active,
    int? maxItems,
  }) {
    return HomeSection(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      collectionId: collectionId ?? this.collectionId,
      coverUrl: coverUrl ?? this.coverUrl,
      displayOrder: displayOrder ?? this.displayOrder,
      active: active ?? this.active,
      maxItems: maxItems ?? this.maxItems,
    );
  }
}
