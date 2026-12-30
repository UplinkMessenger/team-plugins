# Old School RuneScape for Uplink

**1.2.1 · Development build**

Follow public players and share skill gains in one Circle Space. You do not need a RuneScape login, a desktop companion or an API token.

## Set up

Use a native Uplink build with hosted progress support. The portable XP planner still works on older clients. In a compatible debug build, tap **Settings → About → Version** twelve times, then load [the plugin](oldschoolrunescape.uplinkplugin) in **Settings → Developer → Plugins in development**. Review access and enable it. Release builds require the matching reviewed package.

1. Open **Old School RuneScape → Level-up cards**. Choose a Mixed text Space where you can write and use agents. Read-only, paid, blended and web-open Spaces are excluded.
2. To track while all apps are closed, turn on **Keep tracking while offline**. The default runs on this device. To switch an existing roster, note the names, stop tracking and set it up again.
3. Enter up to five public names, separated by commas, then choose **Start tracking**. Add more players in batches up to 25 per roster. Choose a player for levels, XP and activities. **Look up** works without starting a roster.
4. The first successful check creates a quiet baseline. After that, the tracker compares skill levels roughly every five minutes. The public [Hiscores](https://secure.runescape.com/m=hiscore_oldschool/overall) can lag behind the game. Multiple gains for the same player in a check appear on one card.

## Hosted tracking

Uplink stores and processes the player names and levels for up to 30 days and sends names to Jagex. The bot gets permission to post to the chosen Space. The server receives an opaque destination identifier and a public encryption key. Your personal signing key and the keys for reading the Space stay with the clients.

Cards are encrypted and queued even when everyone is offline. Members see them when they open the Space with a compatible client. They do not need the plugin installed. A job retains at most 256 encrypted events for up to 30 days. An expired grant, changed Circle key, lost permissions or unavailable invitation can prevent delivery. Set up tracking again if access changes or the grant expires.

Choose **Stop tracking** while connected to end the job and delete the roster. Removing the last player also stops tracking. If the stop cannot be confirmed, reconnect and try again. Cards already created are not recalled. Anyone in the Space can see them.

[Setup](setup.png) · [Hosted mode](hosted.png) · [Phone roster](preview.png) · [Desktop roster](desktop.png) · [Level-up card](level-up.png)

The screenshots show Uplink's Flutter views with sample players and statistics.

## Rebuild

Run from the team-plugins repository root.

```sh
dart old-school-runescape/generate.dart
dart tool/build.dart --check
dart old-school-runescape/verify.dart
dart analyze --fatal-infos old-school-runescape
```

The Uplink host pins the canonical program. Changes require a matching host review and an updated test fixture. The Marketplace approves the complete file, including screenshot references.

This is an independent integration by @matt. Jagex does not sponsor or endorse it. The [editable SVG](icon.svg) is a vector interpretation of the [Old School RuneScape app icon](https://apps.apple.com/us/app/old-school-runescape/id1269648762). The package embeds a 256 × 256 PNG.
