// Run from the repository root. This builder never runs on a member's device.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:uplink_plugin_kit/sdk.dart';

Expr<int> n(int x) => Expr.literal(x);
Expr<String> s(String x) => Expr.literal(x);
Expr<String> field(String key) => Expr<String>.read(key).trim;

int threshold(int level) {
  var points = 0;
  for (var i = 1; i < level; i++) {
    points += (i + 300 * pow(2, i / 7)).floor();
  }
  return points ~/ 4;
}

String grouped(int value) => value.toString().replaceAllMapped(
  RegExp(r'(\d)(?=(\d{3})+$)'),
  (m) => '${m[1]},',
);

Map<String, Object?> buildManifest() {
  final player = field('player');
  final xp = field('skillxp');
  final rate = field('xprate');
  final cap = n(threshold(99));
  final left = cap - xp.number;
  // Round-trip inputs to distinguish zero from malformed values and saturation.
  final valid = xp.equal(xp.number.asText()).and(xp.number.greaterThan(n(-1)));
  final speed = rate
      .equal(rate.number.asText())
      .and(rate.number.greaterThan(n(0)))
      .and(rate.number.lessThan(n(10000001)));
  final done = xp.number.lessThan(cap).not;
  final missing = xp
      .equal(s(''))
      .choose(
        s('Enter skill XP for a training goal'),
        s('Enter digits only, up to 90M'),
      );

  // Ceiling division, with a separate gate for the optional rate.
  final hours = ((left + rate.number - n(1)) ~/ rate.number);
  final time = valid.choose(
    done.choose(
      s('Level 99 reached'),
      speed.choose(
        hours.asText() + s(' h (rounded up)'),
        s('Add an hourly rate up to 10M'),
      ),
    ),
    s('Add XP and an hourly rate to estimate'),
  );

  // Keep below the portable VM's 64 instructions, including all branches.
  var next = s('99 reached');
  for (final level in [99, 92, 90, 80, 70, 50]) {
    final goal = threshold(level);
    next = Expr<String>.read('skillxp').number
        .lessThan(n(goal))
        .choose(s('Lv $level · ${grouped(goal)} XP'), next);
  }
  final nameOk = player.length.greaterThan(n(0))
      .and(player.length.lessThan(n(13)))
      .and(player.contains(s(',')).not);
  // A copied URL opens the official site only when the member chooses to paste it.
  final base = s('https://secure.runescape.com/m=hiscore_oldschool/');
  var linkOk = nameOk;
  for (final separator in ['&', '#', '?', '%', '+', ';']) {
    linkOk = linkOk.and(Expr<String>.read('player').contains(s(separator)).not);
  }
  final profile =
      base + linkOk.choose(s('hiscorepersonal?user1=') + player, s('overall'));
  final tool = ToolBuilder(
    slots: [ToolSlot.composer, ToolSlot.list, ToolSlot.channel],
    inputs: {
      'player': 'Hiscores player name (optional)',
      'skillxp': 'Skill XP (optional)',
      'xprate': 'XP per hour (optional)',
    },
    lines: {
      'Next milestone': valid.choose(next, missing),
      'Time to 99': time,
    },
    buttons: {
      'Player Hiscores link': ToolAction.copy(profile),
      'Share progress': ToolAction.copy(
        valid.choose(
          s('Road to 99 · ') +
              xp +
              s(' XP · ') +
              done.choose(s('Level 99 reached'), left.asText() + s(' XP left')),
          s('Road to 99 · 13,034,431 XP'),
        ),
      ),
    },
  );
  return tool.manifest({
    'id': 'oldschoolrunescape',
    'name': 'Old School RuneScape',
    'version': '1.2.1',
    'minApp': '0.17.2',
    'tagline': 'Register players for level-up cards in your Space.',
    'description':
        'Unofficial fan tool. Plan training offline and copy a public Hiscores link. On supported Uplink builds, open Level-up cards to add players and select a Mixed text Space.\n\nUplink checks Jagex Hiscores about every five minutes. By default tracking runs on this device. Turn on Keep tracking while offline to let Uplink store the player names and levels for up to 30 days and send encrypted level-up cards to this Space while everyone is away. Everyone in the Space can see the cards. No game login or companion required.\n\nHiscores update after logout or world changes. Use one device per roster. Use Stop tracking to end hosting and delete the roster. Older builds only show the offline planner.',
    'symbol': 'crown',
    'shelf': 'tools',
    'hue': 'red',
    'labels': ['events'],
    'developer': 'matt',
    'support': 'https://github.com/UplinkMessenger/team-plugins/issues',
    'icon': base64Encode(
      File('old-school-runescape/icon.png').readAsBytesSync(),
    ),
  });
}

void main() {
  final manifest = buildManifest();
  final checked = parsePackJson(
    manifest,
    appVersion: '0.17.2',
    submission: true,
  );
  if (!checked.ok)
    throw FormatException(checked.errors.map((e) => e.message).join('\n'));
  File(
    'old-school-runescape/oldschoolrunescape.uplinkplugin',
  ).writeAsBytesSync(checked.canonical!);
  File('old-school-runescape/manifest.json').writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(manifest)}\n',
  );
}
