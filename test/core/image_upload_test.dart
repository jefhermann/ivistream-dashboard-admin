import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

void main() {
  test('type réel lu dans la signature, pas dans le nom', () {
    String? type(List<int> bytes) => ImageUpload.detectType(Uint8List.fromList(bytes));
    expect(type([0xff, 0xd8, 0xff, 0xe0]), 'jpeg');
    expect(type([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]), 'png');
    expect(type([...ascii.encode('RIFF'), 1, 2, 3, 4, ...ascii.encode('WEBP')]), 'webp');
    expect(type(ascii.encode('GIF89a')), isNull);
    expect(type(ascii.encode('RIFF1234WAVE')), isNull);
    expect(type([]), isNull);
  });

  test('Content-Type aligné sur le contenu', () {
    final png = Uint8List.fromList([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);
    expect(ImageUpload(bytes: png, filename: 'affiche.jpg').toMultipartFile().contentType?.mimeType, 'image/png');
  });
}
