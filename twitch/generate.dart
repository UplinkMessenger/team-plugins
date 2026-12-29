// Run from the Team Plugins root. The portable file contains no network code.
import 'dart:convert';
import 'dart:io';

import 'package:uplink_plugin_kit/sdk.dart';

const invitePrefix = 'https://uplinkmessenger.com/join/#';
const watchPrefix = 'https://www.twitch.tv/';
const live = 'Live now · $watchPrefix';
const voice = ' · Join voice ';

Expr<String> s(String text) => Expr.literal(text);
Expr<int> n(int value) => Expr.literal(value);

Map<String, Object?> buildManifest() {
  final channel = Expr<String>.read('channel');
  final invite = Expr<String>.read('invite');
  var login = channel.length
      .greaterThan(n(0))
      .and(channel.length.lessThan(n(26)));
  for (final separator in [' ', '@', '/']) {
    login = login.and(channel.contains(s(separator)).not);
  }
  final watch = s(live) + channel.lower;
  final link = invite
      .startsWith(s(invitePrefix))
      .and(invite.length.greaterThan(n(invitePrefix.length + 65)))
      .and(invite.startsWith(s('${invitePrefix}c.')).not)
      .and(invite.startsWith(s('${invitePrefix}b.')).not);
  // Never copy half an invite. A real owner key or relay can exceed the
  // clipboard limit. At 200 characters the input itself may have been cut.
  final short = (channel.length + invite.length).lessThan(
    n(ToolSession.inputLimit + 1 - live.length - voice.length),
  );
  final fits = link.and(short);
  final draft = watch + fits.choose(s(voice) + invite, s(''));
  final usable = link.and(invite.length.lessThan(n(ToolSession.inputLimit)));
  final tip = usable.choose(
    short.choose(
      s('Both links fit in one copy.'),
      s('Paste the draft, then add the voice invite before sending.'),
    ),
    invite.length
        .lessThan(n(ToolSession.inputLimit))
        .choose(
          s('Paste an Uplink voice invite to include it.'),
          s('Use the original invite. This field stops at 200 characters.'),
        ),
  );
  final tool = ToolBuilder(
    slots: [ToolSlot.composer, ToolSlot.list, ToolSlot.space],
    inputs: {'channel': 'Twitch login', 'invite': 'Voice hangout link'},
    lines: {
      'Go-live draft': login.choose(
        channel.lower +
            usable.choose(s(' · Twitch + voice hangout'), s(' · Twitch only')),
        s('Enter a Twitch login without @ or the URL.'),
      ),
      'How to share': tip,
    },
    buttons: {
      'Copy draft': ToolAction.copy(login.choose(draft, s(''))),
      'Copy voice invite': ToolAction.copy(usable.choose(invite, s(''))),
      'Copy stream link': ToolAction.copy(
        login.choose(s(watchPrefix) + channel.lower, s('')),
      ),
    },
  );
  return tool.manifest({
    'id': 'twitch',
    'name': 'Twitch',
    'version': '1.1.0',
    'minApp': '0.17.2',
    'tagline': 'One go-live post with a voice hangout link.',
    'whatsNew':
        'Connect Twitch in Uplink to announce each broadcast once in a Space.',
    'description':
        'Live features need a Uplink build with native connections. Other builds open the offline tool.\n\n'
        'Choose a Twitch channel and a Space for go-live announcements. Paste a voice hangout invite so friends can watch and talk together. Anyone with that link can join.\n\n'
        'Connect your Twitch account and start monitoring on one device. While Uplink is running, it checks Twitch for a live stream and posts both links once per broadcast. Starting during a stream can announce it immediately. Twitch receives the channel lookup, never the voice invite or the Space.\n\n'
        'The offline draft tool also lets you copy the links and share them yourself. Preview cannot connect to Twitch or send messages. This is an independent integration.',
    'symbol': 'video',
    'shelf': 'tools',
    'hue': 'purple',
    'labels': ['events'],
    'developer': 'matt',
    'support': 'https://github.com/UplinkMessenger/team-plugins/issues',
    'icon': base64Encode(File('twitch/icon.png').readAsBytesSync()),
  });
}

void main() {
  final manifest = utf8.encode(
    '${const JsonEncoder.withIndent('  ').convert(buildManifest())}\n',
  );
  final checked = parsePack(manifest, appVersion: '0.17.2', submission: true);
  if (!checked.ok) {
    throw FormatException(checked.errors.map((e) => e.message).join('\n'));
  }
  void write(String target, List<int> bytes) {
    File('$target.$pid.tmp').writeAsBytesSync(bytes, flush: true);
    File('$target.$pid.tmp').renameSync(target);
  }

  write('twitch/twitch.uplinkplugin', checked.canonical!);
  write('twitch/manifest.json', manifest);
  print('twitch ${checked.sha256}');
}
