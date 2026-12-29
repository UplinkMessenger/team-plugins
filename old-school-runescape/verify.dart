import 'dart:convert';
import 'dart:io';
import 'package:uplink_plugin_kit/sdk.dart';
import 'generate.dart' as source;

void check(bool condition, String why) {
  if (!condition) throw StateError(why);
}

void main() {
  final raw = File(
    'old-school-runescape/oldschoolrunescape.uplinkplugin',
  ).readAsBytesSync();
  final parsed = parsePack(raw, appVersion: '0.17.2', submission: true);
  final expected = parsePackJson(
    source.buildManifest(),
    appVersion: '0.17.2',
    submission: true,
  );
  check(
    parsed.ok &&
        expected.ok &&
        parsed.sha256 == expected.sha256 &&
        utf8.decode(raw) == utf8.decode(parsed.canonical!),
    'Rebuild from source',
  );
  final pack = parsed.pack!;
  check(
    pack.name == 'Old School RuneScape' && pack.developer == 'matt',
    'publisher',
  );
  final tool = pack.tool!;
  final s = ToolSession(tool);
  String copy(String name) =>
      s.copyText(tool.buttons.indexWhere((b) => b.label == name));
  check(
    copy('Player Hiscores link').endsWith('/overall'),
    'blank goes to leaderboard',
  );
  check(pack.version == '1.2.1', 'native tracker version');
  check(!utf8.decode(raw).contains('!track'), 'no chat commands');
  s.edit('player', '  Rune Finch  ');
  check(
    copy('Player Hiscores link') ==
        'https://secure.runescape.com/m=hiscore_oldschool/hiscorepersonal?user1=Rune Finch',
    'multiword profile',
  );
  s.edit('player', 'tester&x=1');
  check(copy('Player Hiscores link').endsWith('/overall'), 'query isolation');
  s.edit('player', 'abcdefghijklmn');
  check(copy('Player Hiscores link').endsWith('/overall'), 'no oversized name');
  check(
    source.threshold(92) == 6517253 && source.threshold(99) == 13034431,
    'xp table',
  );
  for (final level in [50, 70, 80, 90, 92, 99]) {
    final needed = source.threshold(level);
    s.edit('skillxp', '${needed - 1}');
    check(
      s.lines['Next milestone'] == 'Lv $level · ${source.grouped(needed)} XP',
      'before $level',
    );
    s.edit('skillxp', '$needed');
    check(!s.lines['Next milestone']!.startsWith('Lv $level '), 'after $level');
  }
  s.edit('skillxp', '0');
  check(copy('Share progress').contains('13034431 XP left'), 'zero');
  s.edit('skillxp', '6517253');
  s.edit('xprate', '80000');
  check(s.lines['Time to 99'] == '82 h (rounded up)', 'time');
  check(copy('Share progress').contains('6517178 XP left'), 'copy progress');
  s.edit('skillxp', '13034430');
  check(s.lines['Time to 99'] == '1 h (rounded up)', 'one XP');
  s.edit('skillxp', '13034431');
  check(s.lines['Time to 99'] == 'Level 99 reached', 'goal');
  for (final x in ['-1', 'no', '5,000', '90000001', '', '3.5']) {
    s.edit('skillxp', x);
    check(s.lines['Next milestone']!.startsWith('Enter'), 'invalid XP $x');
  }
  s.edit('skillxp', '100');
  for (final rate in ['0', '-2', 'x', '10000001']) {
    s.edit('xprate', rate);
    check(!s.lines['Time to 99']!.contains('rounded'), 'invalid rate');
  }
  check(
    ToolSession(tool).lines['Next milestone'] ==
        'Enter skill XP for a training goal',
    'fresh session',
  );
  print(
    'Package, publisher, native tracker version, XP milestones, rates and session reset passed.',
  );
}
