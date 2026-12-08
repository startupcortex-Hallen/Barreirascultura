import 'enums.dart';
import 'model_parsing.dart';

class CulturalArtist {
  const CulturalArtist({
    required this.id,
    required this.name,
    this.artisticName,
    this.biography = '',
    this.categoryId,
    this.categoryName,
    this.photoUrl,
    this.imageCredit,
    this.imageSourceUrl,
    this.contact,
    this.instagramUrl,
    this.status = ContentStatus.pending,
    this.createdBy,
    this.createdAt,
  });

  final String id;
  final String name;
  final String? artisticName;
  final String biography;
  final String? categoryId;
  final String? categoryName;
  final String? photoUrl;
  final String? imageCredit;
  final String? imageSourceUrl;
  final String? contact;
  final String? instagramUrl;
  final ContentStatus status;
  final String? createdBy;
  final DateTime? createdAt;

  String get displayName {
    final artistic = artisticName?.trim();
    if (artistic != null && artistic.isNotEmpty) return artistic;
    return name;
  }

  factory CulturalArtist.fromJson(Map<String, dynamic> json) {
    final category = parseMap(json['categories']);
    return CulturalArtist(
      id: json['id']?.toString() ?? '',
      name: parseText(json['name']) ?? 'Artista',
      artisticName: parseText(json['artistic_name']),
      biography: parseText(json['biography']) ?? '',
      categoryId:
          parseText(json['category_id']) ?? parseText(category?['id']),
      categoryName:
          parseText(json['category_name']) ?? parseText(category?['name']),
      photoUrl: parseText(json['photo_url']),
      imageCredit: parseText(json['image_credit']),
      imageSourceUrl: parseText(json['image_source_url']),
      contact: parseText(json['contact']),
      instagramUrl: parseText(json['instagram_url']),
      status: ContentStatus.fromWire(json['status']),
      createdBy: parseText(json['created_by']),
      createdAt: parseDateTime(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'artistic_name': artisticName,
    'biography': biography,
    'category_id': categoryId,
    'photo_url': photoUrl,
    'image_credit': imageCredit,
    'image_source_url': imageSourceUrl,
    'contact': contact,
    'instagram_url': instagramUrl,
    'status': status.wire,
    'created_by': createdBy,
  };

  CulturalArtist copyWith({
    String? id,
    String? name,
    String? artisticName,
    String? biography,
    String? categoryId,
    String? categoryName,
    String? photoUrl,
    String? imageCredit,
    String? imageSourceUrl,
    String? contact,
    String? instagramUrl,
    ContentStatus? status,
    String? createdBy,
    DateTime? createdAt,
  }) {
    return CulturalArtist(
      id: id ?? this.id,
      name: name ?? this.name,
      artisticName: artisticName ?? this.artisticName,
      biography: biography ?? this.biography,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      photoUrl: photoUrl ?? this.photoUrl,
      imageCredit: imageCredit ?? this.imageCredit,
      imageSourceUrl: imageSourceUrl ?? this.imageSourceUrl,
      contact: contact ?? this.contact,
      instagramUrl: instagramUrl ?? this.instagramUrl,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
