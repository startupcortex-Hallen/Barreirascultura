import 'enums.dart';
import 'model_parsing.dart';

class ModerationLog {
  const ModerationLog({
    required this.id,
    required this.contentType,
    required this.contentId,
    required this.action,
    this.moderatorId,
    this.reason,
    this.createdAt,
  });

  final String id;
  final ContentType contentType;
  final String contentId;
  final String action;
  final String? moderatorId;
  final String? reason;
  final DateTime? createdAt;

  factory ModerationLog.fromJson(Map<String, dynamic> json) {
    return ModerationLog(
      id: json['id']?.toString() ?? '',
      contentType: ContentType.fromWire(json['content_type']),
      contentId: json['content_id']?.toString() ?? '',
      action: parseText(json['action']) ?? '',
      moderatorId: parseText(json['moderator_id']),
      reason: parseText(json['reason']),
      createdAt: parseDateTime(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'content_type': contentType.wire,
    'content_id': contentId,
    'action': action,
    'moderator_id': moderatorId,
    'reason': reason,
  };
}

class ContentReport {
  const ContentReport({
    required this.id,
    required this.contentType,
    required this.contentId,
    required this.reason,
    this.reporterId,
    this.status = 'open',
    this.createdAt,
  });

  final String id;
  final ContentType contentType;
  final String contentId;
  final String reason;
  final String? reporterId;
  final String status;
  final DateTime? createdAt;

  factory ContentReport.fromJson(Map<String, dynamic> json) {
    return ContentReport(
      id: json['id']?.toString() ?? '',
      contentType: ContentType.fromWire(json['content_type']),
      contentId: json['content_id']?.toString() ?? '',
      reason: parseText(json['reason']) ?? '',
      reporterId: parseText(json['reporter_id']),
      status: parseText(json['status']) ?? 'open',
      createdAt: parseDateTime(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'content_type': contentType.wire,
    'content_id': contentId,
    'reason': reason,
    'reporter_id': reporterId,
    'status': status,
  };
}
