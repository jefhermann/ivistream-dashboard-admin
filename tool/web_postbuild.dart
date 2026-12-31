// Allège le démarrage du site, à lancer après `flutter build web` :
//
//   flutter build web --release --web-content-hash && dart run tool/web_postbuild.dart
//
// 1. Flutter web télécharge TOUTES les polices de FontManifest.json avant la première image. On retire donc
//    les graisses Lucide100…600 de lucide_icons_flutter (≈ 3,3 Mo) : l'app n'utilise que la famille « Lucide ».
// 2. Les polices et manifestes restants sont préchargés depuis index.html, en parallèle du code.
import 'dart:convert';
import 'dart:io';

final _unusedFamily = RegExp(r'^packages/lucide_icons_flutter/Lucide\d+$');

void main(List<String> args) {
  final build = args.isEmpty ? 'build/web' : args.first;
  final assets = Directory('$build/assets');

  final fontManifest = _single(assets, RegExp(r'^FontManifest(\.[0-9a-f]+)?\.json$'));
  final assetManifest = _single(assets, RegExp(r'^AssetManifest\.bin(\.[0-9a-f]+)?\.json$'));

  final families = (jsonDecode(fontManifest.readAsStringSync()) as List<dynamic>).cast<Map<String, dynamic>>();
  final kept = <Map<String, dynamic>>[];
  final fonts = <String>{};
  var removed = 0;
  for (final family in families) {
    final files = (family['fonts'] as List<dynamic>).map((f) => (f as Map<String, dynamic>)['asset'] as String);
    if (_unusedFamily.hasMatch(family['family'] as String)) {
      for (final path in files) {
        final file = File('${assets.path}/${Uri.decodeFull(path)}');
        removed += file.lengthSync();
        file.deleteSync();
      }
    } else {
      kept.add(family);
      fonts.addAll(files);
    }
  }
  fontManifest.writeAsStringSync(jsonEncode(kept));

  final index = File('$build/index.html');
  final html = index.readAsStringSync();
  const marker = '<!-- preload -->';
  if (!html.contains(marker)) _fail('« $marker » absent de ${index.path} (script déjà lancé ?)');
  final preloads = [
    _name(fontManifest),
    _name(assetManifest),
    ...fonts,
  ].map((path) => '<link rel="preload" href="assets/$path" as="fetch" crossorigin>').join('\n  ');
  index.writeAsStringSync(html.replaceFirst(marker, preloads));

  stdout.writeln('Polices inutiles retirées : ${removed ~/ 1024} Ko ; ${fonts.length + 2} ressources préchargées.');
}

String _name(File file) => file.uri.pathSegments.last;

File _single(Directory dir, RegExp name) {
  final found = dir.listSync().whereType<File>().where((f) => name.hasMatch(_name(f))).toList();
  if (found.length != 1) _fail('${name.pattern} : ${found.length} fichier(s) dans ${dir.path}, 1 attendu');
  return found.single;
}

Never _fail(String message) {
  stderr.writeln('web_postbuild : $message');
  exit(1);
}
