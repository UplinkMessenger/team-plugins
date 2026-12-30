# Twitch for Uplink · 1.1.0

Announce each Twitch broadcast once in a Space, with a link to watch and a link to join voice. Automatic posts run in Uplink builds with native connections on the device you configure.

## Set up automatic posts

1. Install and enable the reviewed [Twitch plugin](twitch.uplinkplugin). Open it in Uplink and authorize access in your browser. If Uplink asks for a client ID, use the steps below.
2. Enter the channel login without `@` and select a **Mixed** or **Agents only** text Space where you can post and delegate. Check who can read it.
3. In your voice hangout, choose **Invite people → Copy invite link**. Paste the full invite into the Twitch setup. Anyone who receives the link can join. Uplink keeps the link out of requests to Twitch.
4. Start monitoring on one device. If the channel is already live, the first check can post immediately. Leave Uplink running. Stop monitoring when you no longer want announcements.

Uplink checks Twitch about once a minute. The [channel lookup](https://dev.twitch.tv/docs/api/reference/users/#get-users) identifies the broadcaster. The [stream lookup](https://dev.twitch.tv/docs/api/reference/streams/#get-streams) supplies the broadcast ID. Title edits and a brief disconnect with the same ID do not trigger another announcement. A new ID counts as a new broadcast. Brief or hidden streams can be missed, especially if the device is asleep or [Twitch delays checks](https://dev.twitch.tv/docs/api/guide/#twitch-rate-limits).

## If Uplink asks for a Twitch client ID

[Register a Twitch application](https://dev.twitch.tv/docs/authentication/register-app/) with client type **Public**. Register exactly `http://localhost:42857/` as its OAuth redirect URL, including the final slash. Enter its public client ID in Uplink. The [PKCE sign-in flow](https://dev.twitch.tv/docs/authentication/getting-tokens-oauth/#pkce-enhanced-authorization-code-grant-flow) requires no client secret, stream key or pasted access token. The account signing in may differ from the channel you follow.

Builds can supply a default registration with `--dart-define=UPLINK_TWITCH_CLIENT_ID=your_public_client_id`.

## Offline drafts and preview

Load the portable file under **Settings → Developer → Plugins in development** for a preview. Preview cannot connect to Twitch or send a message. The draft tool clears its fields when closed.

Enter the Twitch login and paste the invite. Choose **Copy draft** to share both links yourself. If both links exceed the 200-character clipboard limit, paste the draft and append **Copy voice invite** before sending. If the invite alone reaches 200 characters, paste the original link from the hangout.

## Package and artwork

The [SVG](icon.svg) is Twitch’s purple Glitch from its [brand kit](https://brand.twitch.com/). The [PNG](icon.png) uses the matching `glitch_flat_purple.png` from the [official archive](https://brand.twitch.com/uploads/Twitch-Brand.zip), scaled to 196 pixels high and centered on a white 256 × 256 canvas. This independent integration has no Twitch endorsement.

From the Team Plugins root with the locked Dart author kit, run the following commands. A package change also requires review of the native provider’s program hash in Uplink.

```sh
dart twitch/generate.dart
dart twitch/verify.dart
dart analyze --fatal-infos twitch
```
