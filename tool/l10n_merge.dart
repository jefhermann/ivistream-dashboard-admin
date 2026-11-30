// Fusionne lib/l10n/fragments/<scope>.<locale>.json dans lib/l10n/app_<locale>.arb.
//
// Chaque feature garde ses clés dans son propre fragment (préfixées par le nom
// de la feature) pour éviter les conflits de merge sur un ARB géant.
//
//   dart run tool/l10n_merge.dart && flutter gen-l10n
import 'dart:convert';
import 'dart:io';

void main() {
  final dir = Directory('lib/l10n/fragments');
  final byLocale = <String, Map<String, dynamic>>{};
  final files = dir.listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  for (final file in files) {
    final name = file.uri.pathSegments.last; // common.fr.json
    final parts = name.split('.');
    if (parts.length != 3) continue;
    final locale = parts[1];
    final content = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final target = byLocale.putIfAbsent(locale, () => {'@@locale': locale});
    for (final entry in content.entries) {
      if (target.containsKey(entry.key) && !entry.key.startsWith('@')) {
        stderr.writeln('Clé dupliquée "${entry.key}" dans $name');
        exitCode = 1;
      }
      target[entry.key] = entry.value;
    }
  }

  const encoder = JsonEncoder.withIndent('  ');
  for (final entry in byLocale.entries) {
    File('lib/l10n/app_${entry.key}.arb').writeAsStringSync('${encoder.convert(entry.value)}\n');
  }
  stdout.writeln('ARB fusionnés : ${byLocale.keys.join(', ')} (${files.length} fragments)');
}
