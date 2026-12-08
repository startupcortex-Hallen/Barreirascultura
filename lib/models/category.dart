import 'model_parsing.dart';

class CulturalCategory {
  const CulturalCategory({
    required this.id,
    required this.name,
    this.slug = '',
    this.description = '',
    this.icon = 'culture',
    this.color,
    this.coverUrl,
    this.coverCredit,
    this.coverSourceUrl,
    this.displayOrder = 0,
    this.active = true,
  });

  final String id;
  final String name;
  final String slug;
  final String description;
  final String icon;
  final String? color;
  final String? coverUrl;
  final String? coverCredit;
  final String? coverSourceUrl;
  final int displayOrder;
  final bool active;

  String get initial => name.trim().isEmpty ? 'C' : name.trim()[0].toUpperCase();

  factory CulturalCategory.fromJson(Map<String, dynamic> json) {
    return CulturalCategory(
      id: json['id']?.toString() ?? '',
      name: parseText(json['name']) ?? 'Categoria',
      slug: parseText(json['slug']) ?? '',
      description: parseText(json['description']) ?? '',
      icon: parseText(json['icon']) ?? 'culture',
      color: parseText(json['color']),
      coverUrl: parseText(json['cover_url']),
      coverCredit: parseText(json['image_credit']),
      coverSourceUrl: parseText(json['image_source_url']),
      displayOrder: parseInt(json['display_order']),
      active: parseBool(json['active'], fallback: true),
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'slug': slug,
    'description': description,
    'icon': icon,
    'color': color,
    'cover_url': coverUrl,
    'image_credit': coverCredit,
    'image_source_url': coverSourceUrl,
    'display_order': displayOrder,
    'active': active,
  };

  CulturalCategory copyWith({
    String? id,
    String? name,
    String? slug,
    String? description,
    String? icon,
    String? color,
    String? coverUrl,
    String? coverCredit,
    String? coverSourceUrl,
    int? displayOrder,
    bool? active,
  }) {
    return CulturalCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      coverUrl: coverUrl ?? this.coverUrl,
      coverCredit: coverCredit ?? this.coverCredit,
      coverSourceUrl: coverSourceUrl ?? this.coverSourceUrl,
      displayOrder: displayOrder ?? this.displayOrder,
      active: active ?? this.active,
    );
  }
}
