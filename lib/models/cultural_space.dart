import 'enums.dart';
import 'model_parsing.dart';

class CulturalSpace {
  const CulturalSpace({
    required this.id,
    required this.name,
    this.description = '',
    this.categoryId,
    this.categoryName,
    this.address,
    this.neighborhood,
    this.latitude,
    this.longitude,
    this.imageUrl,
    this.imageCredit,
    this.imageSourceUrl,
    this.contact,
    this.status = ContentStatus.pending,
    this.createdBy,
    this.createdAt,
  });

  final String id;
  final String name;
  final String description;
  final String? categoryId;
  final String? categoryName;
  final String? address;
  final String? neighborhood;
  final double? latitude;
  final double? longitude;
  final String? imageUrl;
  final String? imageCredit;
  final String? imageSourceUrl;
  final String? contact;
  final ContentStatus status;
  final String? createdBy;
  final DateTime? createdAt;

  bool get hasLocation => latitude != null && longitude != null;

  String get locationLabel {
    final parts = [neighborhood, address]
        .where((item) => item != null && item.trim().isNotEmpty)
        .cast<String>();
    return parts.isEmpty ? 'Barreiras, Bahia' : parts.join(' - ');
  }

  factory CulturalSpace.fromJson(Map<String, dynamic> json) {
    final category = parseMap(json['categories']);
    return CulturalSpace(
      id: json['id']?.toString() ?? '',
      name: parseText(json['name']) ?? 'Espaco cultural',
      description: parseText(json['description']) ?? '',
      categoryId:
          parseText(json['category_id']) ?? parseText(category?['id']),
      categoryName:
          parseText(json['category_name']) ?? parseText(category?['name']),
      address: parseText(json['address']),
      neighborhood: parseText(json['neighborhood']),
      latitude: parseDouble(json['latitude']),
      longitude: parseDouble(json['longitude']),
      imageUrl: parseText(json['image_url']),
      imageCredit: parseText(json['image_credit']),
      imageSourceUrl: parseText(json['image_source_url']),
      contact: parseText(json['contact']),
      status: ContentStatus.fromWire(json['status']),
      createdBy: parseText(json['created_by']),
      createdAt: parseDateTime(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    'category_id': categoryId,
    'address': address,
    'neighborhood': neighborhood,
    'latitude': latitude,
    'longitude': longitude,
    'image_url': imageUrl,
    'image_credit': imageCredit,
    'image_source_url': imageSourceUrl,
    'contact': contact,
    'status': status.wire,
    'created_by': createdBy,
  };

  CulturalSpace copyWith({
    String? id,
    String? name,
    String? description,
    String? categoryId,
    String? categoryName,
    String? address,
    String? neighborhood,
    double? latitude,
    double? longitude,
    String? imageUrl,
    String? imageCredit,
    String? imageSourceUrl,
    String? contact,
    ContentStatus? status,
    String? createdBy,
    DateTime? createdAt,
  }) {
    return CulturalSpace(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      address: address ?? this.address,
      neighborhood: neighborhood ?? this.neighborhood,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      imageUrl: imageUrl ?? this.imageUrl,
      imageCredit: imageCredit ?? this.imageCredit,
      imageSourceUrl: imageSourceUrl ?? this.imageSourceUrl,
      contact: contact ?? this.contact,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
