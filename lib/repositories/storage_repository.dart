import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Репозиторій для завантаження та отримання медіафайлів у Supabase Storage (ЛР6, FR-6)
class StorageRepository {
  static const String _bucketName = 'avatars';
  static const int maxAvatarSizeBytes = 2 * 1024 * 1024; // 2 МБ згідно з ЛР2 FR-6

  final SupabaseClient? _clientInstance;

  StorageRepository([this._clientInstance]);

  static final StorageRepository instance = StorageRepository();

  SupabaseClient get _client => _clientInstance ?? Supabase.instance.client;

  /// Валідує формат (JPG/PNG) та розмір (<= 2 МБ) і завантажує аватарку у bucket `avatars`.
  /// Повертає публічне HTTPS-посилання на завантажений файл.
  Future<String> uploadAvatar({
    required Uint8List bytes,
    required String fileName,
    required String userId,
  }) async {
    final lowerName = fileName.toLowerCase();
    final bool isJpg = lowerName.endsWith('.jpg') || lowerName.endsWith('.jpeg');
    final bool isPng = lowerName.endsWith('.png');

    if (!isJpg && !isPng) {
      throw const StorageValidationException(
        'Непідтримуваний формат файлу. Оберіть зображення JPG або PNG.',
      );
    }

    if (bytes.lengthInBytes > maxAvatarSizeBytes) {
      throw const StorageValidationException(
        'Розмір файлу перевищує 2 МБ. Оберіть менше зображення.',
      );
    }

    final ext = isPng ? 'png' : 'jpg';
    final contentType = isPng ? 'image/png' : 'image/jpeg';
    final filePath = '$userId/avatar_${DateTime.now().millisecondsSinceEpoch}.$ext';

    await _client.storage.from(_bucketName).uploadBinary(
          filePath,
          bytes,
          fileOptions: FileOptions(
            contentType: contentType,
            upsert: true,
          ),
        );

    return _client.storage.from(_bucketName).getPublicUrl(filePath);
  }
}

/// Виняток валідації файлу перед завантаженням у хмарне сховище
class StorageValidationException implements Exception {
  final String message;
  const StorageValidationException(this.message);

  @override
  String toString() => message;
}
