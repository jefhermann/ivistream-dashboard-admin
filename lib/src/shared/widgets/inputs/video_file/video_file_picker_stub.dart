import 'package:ivistream_dashboard_admin/src/shared/widgets/inputs/video_file/picked_video_file.dart';

/// Hors web (tests VM) : sélection de fichier non supportée.
Future<PickedVideoFile?> pickVideoFile() => throw UnsupportedError('Video picking is only available on the web');
