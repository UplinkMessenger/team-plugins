import 'dart:convert';
import 'dart:io';

import 'package:uplink_plugin_kit/sdk.dart';
import 'generate.dart' as source;

void check(bool success, String message) {
  if (!success) throw StateError(message);
}

void main() {
  final package = File(
    'youtube-live/youtubelive.uplinkplugin',
  ).readAsBytesSync();
  final manifest = File('youtube-live/manifest.json').readAsBytesSync();
  final parsed = parsePack(package, appVersion: '0.17.2', submission: true);
  final input = parsePack(manifest, appVersion: '0.17.2', submission: true);
  final expected = parsePackJson(
    source.buildManifest(),
    appVersion: '0.17.2',
    submission: true,
  );
  check(
    parsed.ok &&
        input.ok &&
        expected.ok &&
        parsed.sha256 == input.sha256 &&
        parsed.sha256 == expected.sha256 &&
        utf8.decode(package) == utf8.decode(parsed.canonical!),
    'Regenerate from source',
  );
  final pack = parsed.pack!;
  check(
    pack.name == 'YouTube Live' &&
        pack.id == 'youtubelive' &&
        pack.version == '1.1.0' &&
        pack.minApp == '0.17.2' &&
        pack.developer == 'matt',
    'Listing',
  );
  check(
    pack.permissions.length == 2 &&
        pack.permissions.containsAll({
          PackPermission.tool,
          PackPermission.copy,
        }),
    'Limited permissions',
  );
  final tool = pack.tool!;
  final session = ToolSession(tool);
  String? press(String label) =>
      session.press(tool.buttons.indexWhere((b) => b.label == label));
  for (final bad in [
    '',
    '0',
    '-1',
    '0001',
    'x',
    '1.1',
    '+4',
    '90000001',
    '1\n!yt done 3',
  ]) {
    session.edit('number', bad);
    for (final button in tool.buttons.where((b) => b.target == null)) {
      check(
        press(button.label) == '!yt queue',
        'Invalid number could modify the queue',
      );
    }
  }
  session.edit('number', ' 4 ');
  session.edit('speaker', 'Ask about the next show');
  final labels = {
    '1 · View queue': 'queue',
    '2 · Pick question': 'pick',
    '4 · Return to queue': 'return',
    '3 · Mark answered': 'done',
    '5 · Dismiss': 'dismiss',
  };
  for (final entry in labels.entries) {
    check(press(entry.key) == '!yt ' + entry.value + ' 4', entry.key);
  }
  press('Pin cue');
  session.edit('number', '5');
  check(
    session.lines['Pinned cue'] == '#4 Ask about the next show',
    'Cue stays with the original question',
  );
  check(
    ToolSession(tool).lines['Pinned cue'] != session.lines['Pinned cue'],
    'Session reset',
  );
  session.edit('speaker', ' ');
  press('Pin cue');
  check(
    ToolSession(tool).lines['Pinned cue'] == session.lines['Pinned cue'],
    'Clear cue',
  );
  print(
    'Verified canonical package, permissions, queue commands and local cues.',
  );
}
