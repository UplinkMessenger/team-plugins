// Run from the Team Plugins root. Only checked instructions ship to Uplink.
import 'dart:convert';
import 'dart:io';

import 'package:uplink_plugin_kit/sdk.dart';

Expr<String> s(String value) => Expr.literal(value);

Map<String, Object?> buildManifest() {
  final number = Expr<String>.read('number').trim;
  final cue = Expr<String>.read('speaker').trim;
  final pinned = Expr<String>.read('pinned');
  // Reject signs, leading zeros, overflow and extra commands.
  final valid = number
      .equal(number.number.asText())
      .and(number.number.greaterThan(Expr.literal(0)));
  final list = s('!yt queue');
  final selected = valid.choose(s('#') + number, s(''));
  final prompt = number
      .equal(s(''))
      .choose(
        s('View the queue to find a question number.'),
        s('Enter digits only, starting at 1.'),
      );
  ToolAction command(String verb) =>
      ToolAction.copy(valid.choose(s('!yt $verb ') + number, list));
  final tool = ToolBuilder(
    slots: [ToolSlot.composer, ToolSlot.channel, ToolSlot.list],
    inputs: {
      'number': 'Question number (optional)',
      'speaker': 'Host cue (optional, local only)',
    },
    state: {'pinned': ''},
    lines: {
      'Moderator Space': s(
        'Send commands only in the moderator Space linked to this stream.',
      ),
      'Pinned cue': pinned
          .equal(s(''))
          .choose(s('Pin a note while you review questions.'), pinned),
      'Selection': valid.choose(
        selected + s(' · Pick one question at a time.'),
        prompt,
      ),
    },
    buttons: {
      '1 · View queue': ToolAction.copy(
        valid.choose(list + s(' ') + number, list),
      ),
      '2 · Pick question': command('pick'),
      '3 · Mark answered': command('done'),
      '4 · Return to queue': command('return'),
      '5 · Dismiss': command('dismiss'),
      'Pin cue': ToolAction.set(
        'pinned',
        cue.equal(s('')).choose(s(''), (selected + s(' ') + cue).trim),
      ),
    },
  );
  return tool.manifest({
    'id': 'youtubelive',
    'name': 'YouTube Live',
    'version': '1.1.0',
    'minApp': '0.17.2',
    'tagline': 'Manage a moderator queue for viewer questions.',
    'whatsNew':
        'Connect a public live stream in Uplink. Review questions and manage the queue with buttons or moderator commands.',
    'description':
        'Live features need a Uplink build with native connections. Other builds open the offline tool.\n\n'
        'Choose questions for the host from a public YouTube live chat. Sign in for read access or use a YouTube Data API key, then enter the live video ID. Pick one question at a time, mark it answered, return it or dismiss it. Nothing posts to YouTube.\n\n'
        'To work with other moderators, select a private Uplink Space and choose who can use queue commands. Everyone in that Space can read the replies.\n\n'
        'In the offline preview, prepare a command or pin a host cue. Enter a question number to target it. Without a valid number, every copy button lists the queue. Pin a blank note to clear the cue. Closing the preview clears it.\n\n'
        'Independent Uplink integration. YouTube does not sponsor or endorse this plugin.',
    'symbol': 'message-circle-question',
    'shelf': 'tools',
    'hue': 'red',
    'labels': ['events', 'sorting'],
    'developer': 'matt',
    'support': 'https://github.com/UplinkMessenger/team-plugins/issues',
    'icon': base64Encode(File('youtube-live/icon.png').readAsBytesSync()),
  });
}

void main() {
  final source =
      '${const JsonEncoder.withIndent('  ').convert(buildManifest())}\n';
  final parsed = parsePack(
    utf8.encode(source),
    appVersion: '0.17.2',
    submission: true,
  );
  if (!parsed.ok) {
    throw FormatException(
      parsed.errors.map((issue) => issue.message).join('\n'),
    );
  }
  File('youtube-live/manifest.json').writeAsStringSync(source);
  File(
    'youtube-live/youtubelive.uplinkplugin',
  ).writeAsBytesSync(parsed.canonical!);
  stdout.writeln('youtubelive 1.1.0 ${parsed.sha256}');
}
