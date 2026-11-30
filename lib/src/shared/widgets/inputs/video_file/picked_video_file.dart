import 'dart:typed_data';

/// Fichier vidéo choisi par l'utilisateur, lu par morceaux (upload resumable).
abstract interface class PickedVideoFile {
  String get name;
  int get size;

  /// Octets [start, end[.
  Future<Uint8List> read(int start, int end);
}
