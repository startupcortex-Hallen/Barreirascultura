import 'enums.dart';
import 'model_parsing.dart';

class CulturalEntity {
  const CulturalEntity({
    required this.id,
    required this.name,
    this.slug = '',
    this.description = '',
    this.history = '',
    this.categoryId,
    this.categoryName,
    this.logoUrl,
    this.coverUrl,
    this.imageCredit,
    this.imageSourceUrl,
    this.contact,
    this.email,
    this.instagramUrl,
    this.youtubeUrl,
    this.whatsapp,
    this.address,
    this.neighborhood,
    this.district,
    this.latitude,
    this.longitude,
    this.status = ContentStatus.pending,
    this.createdBy,
    this.createdAt,
  });

  final String id;
  final String name;
  final String slug;
  final String description;
  final String history;
  final String? categoryId;
  final String? categoryName;
  final String? logoUrl;
  final String? coverUrl;
  final String? imageCredit;
  final String? imageSourceUrl;
  final String? contact;
  final String? email;
  final String? instagramUrl;
  final String? youtubeUrl;
  final String? whatsapp;
  final String? address;
  final String? neighborhood;
  final String? district;
  final double? latitude;
  final double? longitude;
  final ContentStatus status;
  final String? createdBy;
  final DateTime? createdAt;

  bool get hasLocation => latitude != null && longitude != null;

  String get locationLabel {
    final parts = [neighborhood, district, address]
        .where((item) => item != null && item.trim().isNotEmpty)
        .cast<String>();
    return parts.isEmpty ? 'Barreiras, Bahia' : parts.join(' - ');
  }

  factory CulturalEntity.fromJson(Map<String, dynamic> json) {
    final category = parseMap(json['categories']);
    return CulturalEntity(
      id: json['id']?.toString() ?? '',
      name: parseText(json['name']) ?? 'Entidade cultural',
      slug: parseText(json['slug']) ?? '',
      description: parseText(json['description']) ?? '',
      history: parseText(json['history']) ?? '',
      categoryId:
          parseText(json['category_id']) ?? parseText(category?['id']),
      categoryName:
          parseText(json['category_name']) ?? parseText(category?['name']),
      logoUrl: parseText(json['logo_url']),
      coverUrl: parseText(json['cover_url']),
      imageCredit: parseText(json['image_credit']),
      imageSourceUrl: parseText(json['image_source_url']),
      contact: parseText(json['contact']),
      email: parseText(json['email']),
      instagramUrl: parseText(json['instagram_url']),
      youtubeUrl: parseText(json['youtube_url']),
      whatsapp: parseText(json['whatsapp']),
      address: parseText(json['address']),
      neighborhood: parseText(json['neighborhood']),
      district: parseText(json['district']),
      latitude: parseDouble(json['latitude']),
      longitude: parseDouble(json['longitude']),
      status: ContentStatus.fromWire(json['status']),
      createdBy: parseText(json['created_by']),
      createdAt: parseDateTime(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'slug': slug,
    'description': description,
    'history': history,
    'category_id': categoryId,
    'logo_url': logoUrl,
    'cover_url': coverUrl,
    'image_credit': imageCredit,
    'image_source_url': imageSourceUrl,
    'contact': contact,
    'email': email,
    'instagram_url': instagramUrl,
    'youtube_url': youtubeUrl,
    'whatsapp': whatsapp,
    'address': address,
    'neighborhood': neighborhood,
    'district': district,
    'latitude': latitude,
    'longitude': longitude,
    'status': status.wire,
    'created_by': createdBy,
  };

  CulturalEntity copyWith({
    String? id,
    String? name,
    String? slug,
    String? description,
    String? history,
    String? categoryId,
    String? categoryName,
    String? logoUrl,
    String? coverUrl,
    String? imageCredit,
    String? imageSourceUrl,
    String? contact,
    String? email,
    String? instagramUrl,
    String? youtubeUrl,
    String? whatsapp,
    String? address,
    String? neighborhood,
    String? district,
    double? latitude,
    double? longitude,
    ContentStatus? status,
    String? createdBy,
    DateTime? createdAt,
  }) {
    return CulturalEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      description: description ?? this.description,
      history: history ?? this.history,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      logoUrl: logoUrl ?? this.logoUrl,
      coverUrl: coverUrl ?? this.coverUrl,
      imageCredit: imageCredit ?? this.imageCredit,
      imageSourceUrl: imageSourceUrl ?? this.imageSourceUrl,
      contact: contact ?? this.contact,
      email: email ?? this.email,
      instagramUrl: instagramUrl ?? this.instagramUrl,
      youtubeUrl: youtubeUrl ?? this.youtubeUrl,
      whatsapp: whatsapp ?? this.whatsapp,
      address: address ?? this.address,
      neighborhood: neighborhood ?? this.neighborhood,
      district: district ?? this.district,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
