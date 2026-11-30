import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'package:ivistream_dashboard_admin/src/shared/widgets/inputs/video_file/picked_video_file.dart';

class _WebVideoFile implements PickedVideoFile {
  _WebVideoFile(this._file);

  final web.File _file;

  @override
  String get name => _file.name;

  @override
  int get size => _file.size;

  @override
  Future<Uint8List> read(int start, int end) async {
    final buffer = await _file.slice(start, end).arrayBuffer().toDart;
    return buffer.toDart.asUint8List();
  }
}

/// Ouvre le sélecteur de fichiers du navigateur (vidéos uniquement).
Future<PickedVideoFile?> pickVideoFile() {
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = 'video/*';
  final completer = Completer<PickedVideoFile?>();
  input
    ..addEventListener(
      'change',
      (web.Event _) {
        final files = input.files;
        final file = files != null && files.length > 0 ? files.item(0) : null;
        if (!completer.isCompleted) completer.complete(file == null ? null : _WebVideoFile(file));
      }.toJS,
    )
    // Sans ce listener, annuler la boîte de dialogue laissait le Future en attente.
    ..addEventListener(
      'cancel',
      (web.Event _) {
        if (!completer.isCompleted) completer.complete(null);
      }.toJS,
    )
    ..click();
  return completer.future;
}
