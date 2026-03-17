import 'dart:io';

import 'package:dio/dio.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;
import 'package:template_project/ui/services/environment_service.dart';
import 'package:template_project/ui/services/logger_service.dart';

const _allowedMimeTypes = {
  'image/jpeg',
  'image/png',
  'image/webp',
  'video/mp4',
  'video/quicktime',
  'application/pdf',
};

const _maxImageSize = 5 * 1024 * 1024;
const _maxVideoSize = 50 * 1024 * 1024;
const _maxDocSize = 10 * 1024 * 1024;

class MediaUploadService {
  final Dio _dio = Dio();

  Future<String> uploadMedia({
    required File file,
    String folder = 'upload/images',
    required void Function(double progress) onProgress,
  }) async {
    final mimeType = lookupMimeType(file.path);
    if (mimeType == null) throw Exception('Unable to determine file type');

    _validateFile(file, mimeType);

    final config = EnvironmentService.config;
    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}_${p.basename(file.path)}';
    final cloudinaryUrl =
        'https://api.cloudinary.com/v1_1/${config.cloudinaryCloudName}/upload';

    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path, filename: fileName),
      'upload_preset': config.cloudinaryUploadPreset,
      'folder': folder,
      'public_id': fileName,
    });

    final response = await _dio.post(
      cloudinaryUrl,
      data: formData,
      onSendProgress: (sent, total) {
        if (total > 0) onProgress(sent / total);
      },
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return response.data['secure_url'];
    }

    throw Exception('Upload failed: ${response.statusCode}');
  }

  void _validateFile(File file, String mimeType) {
    final size = file.lengthSync();

    if (!_allowedMimeTypes.contains(mimeType)) {
      throw Exception('Unsupported file type: $mimeType');
    }

    if (mimeType.startsWith('image/') && size > _maxImageSize) {
      throw Exception('Image exceeds 5MB limit');
    }
    if (mimeType.startsWith('video/') && size > _maxVideoSize) {
      throw Exception('Video exceeds 50MB limit');
    }
    if (mimeType == 'application/pdf' && size > _maxDocSize) {
      throw Exception('Document exceeds 10MB limit');
    }
  }
}
