import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/app_config.dart';
import 'supabase_service.dart';

class StorageService {
  Future<String> uploadImage({
    required String userId,
    required String fileName,
    required Uint8List bytes,
  }) async {
    final safeName = fileName
        .replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_')
        .toLowerCase();
    final path =
        '$userId/${DateTime.now().millisecondsSinceEpoch}_$safeName';
    final lower = safeName.toLowerCase();
    final contentType = lower.endsWith('.png')
        ? 'image/png'
        : lower.endsWith('.webp')
            ? 'image/webp'
            : 'image/jpeg';
    final storage = SupabaseService.instance.client.storage;
    await storage.from(AppConfig.mediaBucket).uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: contentType, upsert: false),
        );
    return storage.from(AppConfig.mediaBucket).getPublicUrl(path);
  }
}
