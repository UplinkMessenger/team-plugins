import 'dart:convert';
import 'dart:io';

import 'package:uplink_plugin_kit/sdk.dart';

import 'generate.dart' as source;

void check(bool ok, String why) {
  if (!ok) throw StateError(why);
}

void main() {
  final raw = File('twitch/twitch.uplinkplugin').readAsBytesSync();
  final parsed = parsePack(raw, appVersion: '0.17.2', submission: true);
  final manifest = parsePack(
    File('twitch/manifest.json').readAsBytesSync(),
    appVersion: '0.17.2',
    submission: true,
  );
  final built = parsePackJson(
    source.buildManifest(),
    appVersion: '0.17.2',
    submission: true,
  );
  check(
    parsed.ok &&
        manifest.ok &&
        built.ok &&
        built.sha256 == parsed.sha256 &&
        manifest.sha256 == parsed.sha256 &&
        utf8.decode(raw) == utf8.decode(parsed.canonical!),
    'Rebuild the canonical Twitch package',
  );
  final pack = parsed.pack!;
  check(
    pack.id == 'twitch' &&
        pack.version == '1.1.0' &&
        pack.minApp == '0.17.2' &&
        !parsePack(raw, appVersion: '0.17.1').ok &&
        pack.developer == 'matt' &&
        base64Encode(pack.icon!) ==
            base64Encode(File('twitch/icon.png').readAsBytesSync()),
    'Identity and icon',
  );
  check(
    jsonEncode(pack.json['permissions']) == '["ui.tool","copy"]',
    'Permissions',
  );
  final tool = pack.tool!;
  final session = ToolSession(tool);
  String copy(String label) =>
      session.copyText(tool.buttons.indexWhere((b) => b.label == label));
  String draft() => copy('Copy draft');
  String voice() => copy('Copy voice invite');
  const login = 'Bird_Club';
  const url = 'https://www.twitch.tv/bird_club';
  const watch = 'Live now · $url';
  final invite = '${source.invitePrefix}${'a' * 64}.R2FtZSBuaWdodA';
  for (final bad in ['', '@bird', 'two names', '$url/', 'x' * 26]) {
    session.edit('channel', bad);
    check(draft().isEmpty && copy('Copy stream link').isEmpty, 'Invalid login');
  }
  session.edit('channel', login);
  check(draft() == watch && copy('Copy stream link') == url, 'Watch only');
  for (final bad in [
    'https://example.com/join/#${'b' * 64}.WA',
    '${source.invitePrefix}c.${'a' * 64}.WA',
    '${source.invitePrefix}b.${'a' * 64}.WA',
    '${source.invitePrefix}x',
  ]) {
    session.edit('invite', bad);
    check(draft() == watch && voice().isEmpty, 'No unrelated links');
  }
  session.edit('invite', invite);
  check(
    draft() == '$watch · Join voice $invite' && voice() == invite,
    'Combined draft',
  );
  check(
    session.lines['Go-live draft'] == 'bird_club · Twitch + voice hangout',
    'Short summary',
  );
  final boundary = invite.padRight(
    ToolSession.inputLimit - watch.length - source.voice.length,
    'x',
  );
  session.edit('invite', boundary);
  check(
    draft().length == 200 && draft().endsWith(boundary),
    'Full 200-character post',
  );
  for (final long in ['${boundary}x', '$invite.02${'f' * 64}']) {
    session.edit('invite', long);
    check(
      draft() == watch &&
          voice() == long &&
          session.lines['How to share']!.contains('before sending'),
      'Two copies',
    );
  }
  session.edit('invite', invite.padRight(230, 'x'));
  check(
    draft() == watch &&
        voice().isEmpty &&
        session.lines['How to share']!.contains('original'),
    'No truncated invites',
  );
  check(
    ToolSession(tool).lines['Go-live draft']!.startsWith('Enter'),
    'No retained invite',
  );
  print('Twitch package, icon, permissions, drafts and copy limits passed.');
}
