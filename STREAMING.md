# Streaming in Uplink

The 1.1.0 packages include offline tools compatible with Uplink 0.17.2. Live features require a build with the native connection host. Install the reviewed plugin and open its tool. For development, use an Uplink debug build with the matching providers, enable Developer mode and import the exact package under Plugins in development. An ordinary draft can run its offline tool only.

| Plugin | What to connect | What happens in Uplink |
| --- | --- | --- |
| [Twitch](twitch/README.md) | Channel, voice invite, target Space and browser sign-in | Uplink checks for a broadcast every minute and announces it once on this device. A broadcast already in progress can trigger a post immediately. |
| [YouTube Live](youtube-live/README.md) | Public video and a desktop sign-in or API key | Pick, answer, return and dismiss questions locally. Optionally choose a private Mixed Space and select moderators. Everyone in that Space can see the replies. |
| [OBS](obs/README.md) | Local authenticated OBS WebSocket on desktop | See stream status and elapsed time and get a reminder to silence notifications. |

Keep Uplink running on one device for each connection. Mobile monitoring pauses in the background. Desktop can continue while minimized. Uplink holds the credentials on that device. Disconnect to remove the credentials and revoke the local Space agent. Posts already sent stay in the Space. Keep invite links and credentials private. No Uplink API server or separate launcher is required.

## Verification

Run these checks in Team Plugins after installing locked dependencies.

```sh
dart analyze --fatal-infos
dart run tool/build.dart --check
dart twitch/verify.dart
dart youtube-live/verify.dart
dart obs/verify.dart
```

Run `flutter test --no-pub test/plugins/live` in the matching Uplink app checkout. Changes to the program require a new pinned digest and review. Public OAuth IDs can be supplied at build time with `UPLINK_TWITCH_CLIENT_ID` and `UPLINK_YOUTUBE_CLIENT_ID`. See the individual setup guides for manual configuration. Keep client secrets out of the packages and build flags.
