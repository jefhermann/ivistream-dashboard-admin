import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Image choisie par l'utilisateur, à envoyer en multipart.
class ImageUpload {
  final Uint8List bytes;
  final String filename;

  const ImageUpload({required this.bytes, required this.filename});

  /// Limite de l'API par fichier.
  static const int maxBytes = 5 * 1024 * 1024;

  /// Type réel (`jpeg`, `png`, `webp`) lu dans la signature, comme le fait
  /// l'API ; `null` pour tout autre format, qu'elle refuse.
  static String? detectType(Uint8List b) {
    bool at(int offset, List<int> signature) {
      if (b.length < offset + signature.length) return false;
      for (var i = 0; i < signature.length; i++) {
        if (b[offset + i] != signature[i]) return false;
      }
      return true;
    }

    if (at(0, const [0xff, 0xd8, 0xff])) return 'jpeg';
    if (at(0, const [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a])) return 'png';
    // « RIFF » puis « WEBP ».
    if (at(0, const [0x52, 0x49, 0x46, 0x46]) && at(8, const [0x57, 0x45, 0x42, 0x50])) return 'webp';
    return null;
  }

  MultipartFile toMultipartFile() => MultipartFile.fromBytes(bytes, filename: filename, contentType: _mediaType());

  DioMediaType _mediaType() => DioMediaType('image', detectType(bytes) ?? 'jpeg');
}
