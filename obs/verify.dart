import 'dart:convert';
import 'dart:io';

import 'package:uplink_plugin_kit/png.dart';
import 'package:uplink_plugin_kit/sdk.dart';

import 'generate.dart' as source;

void check(bool pass, String reason) {
  if (!pass) throw StateError(reason);
}

void main() {
  final bytes = File('obs/obs.uplinkplugin').readAsBytesSync();
  final expected = parsePackJson(
    source.buildManifest(),
    appVersion: '0.17.2',
    submission: true,
  );
  final manifest = parsePack(
    File('obs/manifest.json').readAsBytesSync(),
    appVersion: '0.17.2',
    submission: true,
  );
  final result = parsePack(bytes, appVersion: '0.17.2', submission: true);
  check(
    result.ok &&
        expected.ok &&
        manifest.ok &&
        result.sha256 == expected.sha256 &&
        result.sha256 == manifest.sha256 &&
        utf8.decode(bytes) == utf8.decode(result.canonical!),
    'Regenerate the OBS manifest and canonical package.',
  );
  final pack = result.pack!;
  check(
    pack.id == 'obs' && pack.name == 'OBS' && pack.developer == 'matt',
    'Check plugin identity.',
  );
  final png = pngInfo(base64Decode(pack.json['icon']! as String))!;
  check(
    png.width == 128 &&
        png.height == 128 &&
        png.bitDepth == 8 &&
        png.colorType == 6 &&
        png.interlace == 0,
    'Check logo encoding.',
  );
  check(
    pack.permissions.length == 2 &&
        pack.permissions.containsAll({
          PackPermission.copy,
          PackPermission.tool,
        }),
    'Unexpected permission.',
  );
  final tool = pack.tool!;
  check(
    !tool.usesCall &&
        tool.slots.contains(ToolSlot.list) &&
        tool.slots.contains(ToolSlot.call),
    'Check placements.',
  );
  final session = ToolSession(tool);
  String? press(String label) =>
      session.press(tool.buttons.indexWhere((b) => b.label == label));
  String line(String name) => session.lines[name]!;
  check(
    pack.version == '1.1.0' && pack.minApp == '0.17.2',
    'Check native integration version.',
  );
  check(tool.inputs.isEmpty, 'The checklist must never collect credentials.');
  check(
    !parsePack(bytes, appVersion: '0.17.1').ok,
    'Older Uplink releases must reject this version.',
  );
  check(
    press('WebSocket setup guide') ==
        'https://obsproject.com/kb/remote-control-guide',
    'Only copy the fixed official guide URL.',
  );
  String notice() => line('Notifications');

  for (final first in ['I checked the preview', 'I silenced notifications']) {
    press('Reset checks');
    check(
      notice().contains('before going live') &&
          line('Preview').contains('private'),
      'Reset the checklist.',
    );
    final second = first == 'I checked the preview'
        ? 'I silenced notifications'
        : 'I checked the preview';
    for (final name in [first, first, second, second]) {
      check(press(name) == null, 'Acknowledgements must never copy data.');
    }
    check(
      notice().contains('marked') && line('Preview').contains('You checked'),
      'Both checks must stick in either order.',
    );
  }
  final fresh = ToolSession(tool);
  check(
    fresh.lines['Notifications']!.contains('before going live') &&
        fresh.lines['Preview']!.contains('private'),
    'Closing clears the session.',
  );
  print(
    'OBS package, logo, permissions, version and offline checklist passed.',
  );
}
