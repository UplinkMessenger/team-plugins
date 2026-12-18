import 'dart:convert';
import 'dart:io';

import 'package:uplink_plugin_kit/sdk.dart';

void main(List<String> args) {
  final check = args.length == 1 && args.single == '--check';
  if (args.isNotEmpty && !check)
    throw ArgumentError('Use --check or no arguments.');
  final ids = <String>{};
  final outputs = <File, List<int>>{};
  final manifests =
      Directory.current
          .listSync()
          .whereType<Directory>()
          .map((dir) => File('${dir.path}/manifest.json'))
          .where((f) => f.existsSync())
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  if (manifests.isEmpty) throw StateError('Run from the repository root.');
  for (final file in manifests) {
    final original = file.readAsBytesSync();
    final result = parsePack(original, appVersion: '', checkMinApp: false);
    if (!result.ok)
      throw FormatException(
        '${file.path}: ${result.errors.map((i) => i.message).join(', ')}',
      );
    final pack = result.pack!;
    if (!ids.add(pack.id)) throw StateError('Duplicate plugin ID: ${pack.id}');
    // Preview packs acquire their real publisher in the submission form.
    final preview = parsePackJson(
      {...pack.json, 'developer': pack.developer ?? 'exampledev'},
      appVersion: '',
      checkMinApp: false,
      submission: true,
    );
    if (!preview.ok)
      throw FormatException(
        '${file.path}: ${preview.errors.map((i) => i.message).join(', ')}',
      );
    final existing = file.parent
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.uplinkplugin'))
        .toList();
    final output = existing.isEmpty
        ? File('${file.parent.path}/${pack.id}.uplinkplugin')
        : existing.single;
    outputs[output] = result.canonical!;
    stdout.writeln('${pack.id} ${pack.version} ${result.sha256}');
  }
  for (final entry in outputs.entries) {
    if (check) {
      if (!entry.key.existsSync() ||
          base64Encode(entry.key.readAsBytesSync()) !=
              base64Encode(entry.value)) {
        throw StateError(
          'Rebuild ${entry.key.path} with dart run tool/build.dart',
        );
      }
    } else {
      entry.key.writeAsBytesSync(entry.value);
    }
  }
}
