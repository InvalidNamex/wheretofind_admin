import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wheretofind/core/services/supabase_service.dart';

class StorageService {
  /// Upload image bytes to a Supabase Storage bucket.
  /// Returns the public URL of the uploaded file.
  Future<String> uploadImage({
    required String bucket,
    required String fileName,
    required Uint8List bytes,
    String? mimeType,
  }) async {
    final path = '${DateTime.now().millisecondsSinceEpoch}_$fileName';
    await supabase.storage
        .from(bucket)
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: mimeType ?? 'image/jpeg'),
        );
    final publicUrl = supabase.storage.from(bucket).getPublicUrl(path);
    return publicUrl;
  }

  /// Delete an image from a Supabase Storage bucket by its path.
  Future<void> deleteImage({
    required String bucket,
    required String path,
  }) async {
    await supabase.storage.from(bucket).remove([path]);
  }

  /// Extract the storage path from a public URL for deletion.
  String? extractPathFromUrl(String url, String bucket) {
    final marker = '/storage/v1/object/public/$bucket/';
    final index = url.indexOf(marker);
    if (index == -1) return null;
    return url.substring(index + marker.length);
  }
}
