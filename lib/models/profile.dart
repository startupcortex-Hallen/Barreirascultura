import 'enums.dart';
import 'model_parsing.dart';

class UserProfile {
  const UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
    this.avatarUrl,
    this.role = UserRole.user,
    this.createdAt,
  });

  final String id;
  final String fullName;
  final String email;
  final String? phone;
  final String? avatarUrl;
  final UserRole role;
  final DateTime? createdAt;

  bool get isAdmin => role.isAdmin;
  bool get canModerate => role.canModerate;
  bool get canContribute => role.canContribute;

  String get firstName {
    final name = fullName.trim();
    if (name.isEmpty) return email.split('@').first;
    return name.split(RegExp(r'\s+')).first;
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id']?.toString() ?? '',
      fullName: parseText(json['full_name']) ?? parseText(json['name']) ?? '',
      email: parseText(json['email']) ?? '',
      phone: parseText(json['phone']),
      avatarUrl: parseText(json['avatar_url']),
      role: UserRole.fromWire(json['role']),
      createdAt: parseDateTime(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'full_name': fullName,
    'email': email,
    'phone': phone,
    'avatar_url': avatarUrl,
    'role': role.wire,
  };

  UserProfile copyWith({
    String? fullName,
    String? phone,
    String? avatarUrl,
    UserRole? role,
  }) {
    return UserProfile(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
      createdAt: createdAt,
    );
  }
}
