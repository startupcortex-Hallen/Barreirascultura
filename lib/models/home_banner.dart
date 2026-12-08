import 'model_parsing.dart';

class HomeBanner {
  const HomeBanner({
    required this.id,
    required this.title,
    this.subtitle,
    required this.imageUrl,
    this.imageCredit,
    this.imageSourceUrl,
    this.targetType = 'route',
    this.targetId,
    this.route,
    this.displayOrder = 0,
    this.active = true,
  });

  final String id;
  final String title;
  final String? subtitle;
  final String imageUrl;
  final String? imageCredit;
  final String? imageSourceUrl;
  final String targetType;
  final String? targetId;
  final String? route;
  final int displayOrder;
  final bool active;

  String get effectiveRoute {
    final explicit = route?.trim();
    if (explicit != null && explicit.isNotEmpty) return explicit;
    final id = targetId;
    if (id == null || id.isEmpty) return '/';
    switch (targetType) {
      case 'category':
        return '/categoria/$id';
      case 'media':
        return '/midia/$id';
      case 'entity':
        return '/entidade/$id';
      case 'project':
        return '/projeto/$id';
      case 'artist':
        return '/artista/$id';
      case 'space':
        return '/espaco/$id';
      case 'collection':
        return '/colecao/$id';
      default:
        return '/';
    }
  }

  bool get opensMedia => targetType == 'media';

  factory HomeBanner.fromJson(Map<String, dynamic> json) {
    final image = parseText(json['image_url']);
    return HomeBanner(
      id: json['id']?.toString() ?? '',
      title: parseText(json['title']) ?? 'Destaque cultural',
      subtitle: parseText(json['subtitle']),
      imageUrl: image ?? '',
      imageCredit: parseText(json['image_credit']),
      imageSourceUrl: parseText(json['image_source_url']),
      targetType: parseText(json['target_type']) ?? 'route',
      targetId: parseText(json['target_id']),
      route: parseText(json['route']),
      displayOrder: parseInt(json['display_order']),
      active: parseBool(json['active'], fallback: true),
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'subtitle': subtitle,
    'image_url': imageUrl,
    'image_credit': imageCredit,
    'image_source_url': imageSourceUrl,
    'target_type': targetType,
    'target_id': targetId,
    'route': route,
    'display_order': displayOrder,
    'active': active,
  };

  HomeBanner copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? imageUrl,
    String? imageCredit,
    String? imageSourceUrl,
    String? targetType,
    String? targetId,
    String? route,
    int? displayOrder,
    bool? active,
  }) {
    return HomeBanner(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      imageUrl: imageUrl ?? this.imageUrl,
      imageCredit: imageCredit ?? this.imageCredit,
      imageSourceUrl: imageSourceUrl ?? this.imageSourceUrl,
      targetType: targetType ?? this.targetType,
      targetId: targetId ?? this.targetId,
      route: route ?? this.route,
      displayOrder: displayOrder ?? this.displayOrder,
      active: active ?? this.active,
    );
  }
}
