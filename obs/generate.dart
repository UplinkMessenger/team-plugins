// Run from the Team Plugins root. Only checked JSON ships in the portable tool.
import 'dart:convert';
import 'dart:io';

import 'package:uplink_plugin_kit/sdk.dart';

Expr<String> text(String value) => Expr.literal(value);

Map<String, Object?> buildManifest() {
  // One state lets a single press reset all checks before the next stream.
  // Only Uplink's trusted desktop provider handles live data and credentials.
  final checks = Expr<String>.read('checks');
  final done = checks.equal(text('both'));
  final quiet = checks.equal(text('quiet')).or(done);
  final preview = checks.equal(text('preview')).or(done);
  return ToolBuilder(
    slots: [ToolSlot.list, ToolSlot.call],
    state: {'checks': 'none'},
    lines: {
      'Notifications': quiet.choose(
        text('You marked notifications as silent.'),
        text('Silence notifications before going live.'),
      ),
      'Preview': preview.choose(
        text('You checked the OBS preview.'),
        text('Check the OBS preview for private windows and chats.'),
      ),
      'Sound': text('Check in-app sounds in Notifications & sounds.'),
    },
    buttons: {
      'I checked the preview': ToolAction.set(
        'checks',
        quiet.choose(text('both'), text('preview')),
      ),
      'I silenced notifications': ToolAction.set(
        'checks',
        preview.choose(text('both'), text('quiet')),
      ),
      'Reset checks': ToolAction.set('checks', text('none')),
      'WebSocket setup guide': ToolAction.copy(
        text('https://obsproject.com/kb/remote-control-guide'),
      ),
    },
  ).manifest({
    'id': 'obs',
    'name': 'OBS',
    'version': '1.1.0',
    'minApp': '0.17.2',
    'tagline': 'Check stream status and remember to silence notifications.',
    'description':
        'Live features need a Uplink build with native connections. Other builds open the offline tool.\n\n'
        'Connect Uplink to OBS Studio on this computer. See whether the stream is live, idle or reconnecting, check elapsed time and get a reminder to silence notifications when you go live.\n\n'
        'Live monitoring needs a reviewed install on desktop. Enable the WebSocket server and authentication in OBS, then enter the port and WebSocket password in Uplink. Stream status stays on this device. Uplink never controls OBS, changes your notification settings or posts to chat.\n\n'
        'The checklist works offline from Messages or call controls. Check notifications, sounds and the OBS preview before you stream. Closing the checklist clears its checks.\n\n'
        'This independent integration is unaffiliated with the OBS Project.',
    'symbol': 'video',
    'hue': 'graphite',
    'shelf': 'tools',
    'labels': ['quiet', 'events'],
    'developer': 'matt',
    'support': 'https://github.com/UplinkMessenger/team-plugins/issues',
    'icon': base64Encode(File('obs/icon.png').readAsBytesSync()),
  });
}

void main() {
  final json =
      '${const JsonEncoder.withIndent('  ').convert(buildManifest())}\n';
  final result = parsePack(
    utf8.encode(json),
    appVersion: '0.17.2',
    submission: true,
  );
  if (!result.ok) throw FormatException(result.errors.join('\n'));
  File('obs/manifest.json').writeAsStringSync(json);
  File('obs/obs.uplinkplugin').writeAsBytesSync(result.canonical!);
  print('obs ${result.pack!.version} ${result.sha256}');
}
