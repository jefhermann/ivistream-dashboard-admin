import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Image choisie par l'utilisateur, à envoyer en multipart.
class ImageUpload {
  final Uint8List bytes;
  final String filename;

  const ImageUpload({required this.bytes, required this.filename});

  MultipartFile toMultipartFile() => MultipartFile.fromBytes(bytes, filename: filename, contentType: _mediaType());

  DioMediaType _mediaType() {
    final ext = filename.split('.').last.toLowerCase();
    switch (ext) {
      case 'png':
        return DioMediaType('image', 'png');
      case 'webp':
        return DioMediaType('image', 'webp');
      default:
        return DioMediaType('image', 'jpeg');
    }
  }
}
