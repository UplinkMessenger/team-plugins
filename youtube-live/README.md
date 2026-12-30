# YouTube Live for Uplink

Install [YouTube Live 1.1.0](youtubelive.uplinkplugin) in Uplink builds with native connections. An approved installation opens the live queue in Uplink. The development preview works offline.

## Connect a stream

1. Open **YouTube Live** and paste the public stream's watch link, live link, youtu.be link or 11-character video ID. The stream needs an active live chat.
2. On desktop, sign in with Google for read access. If Uplink prompts for a client ID, enter the ID of a [Google Desktop app OAuth client](https://developers.google.com/identity/protocols/oauth2/native-app). Builds configured with `UPLINK_YOUTUBE_CLIENT_ID` supply it automatically. On mobile, or as an alternative on desktop, enter a [restricted API key](https://cloud.google.com/docs/authentication/api-keys-best-practices) for [YouTube Data API v3](https://developers.google.com/youtube/v3/getting-started). Keep credentials out of chat.
3. Keep the queue on this device or choose one private moderator Space. For a shared queue, use a **Mixed** text Space and choose which Circle members may run commands. The owner is always included. Everyone in that Space can read the replies.
4. Connect and ask viewers to use a question mark or start their message with `Q:` or `!q `. Only new questions enter the queue.

## Run the queue

**Pick** moves one question to the top for the host. **Mark answered** removes it. **Return to queue** puts it back in its original position. **Dismiss** removes a question without marking it answered. These actions leave the YouTube chat unchanged.

Moderators can use the following commands in the linked Space.

| Command | What happens |
| --- | --- |
| `!yt queue` | See the current pick and up to four waiting questions. |
| `!yt queue 5` | List waiting questions starting at number 5. |
| `!yt pick 5` | Select question 5 for the host. |
| `!yt done 5` | Mark the picked question answered. |
| `!yt return 5` | Return the pick to the queue. |
| `!yt dismiss 5` | Remove a question. |

## Limits and privacy

Uplink looks up the [active chat](https://developers.google.com/youtube/v3/docs/videos#liveStreamingDetails.activeLiveChatId), then reads [live messages](https://developers.google.com/youtube/v3/live/docs/liveChatMessages/list) no more often than every ten seconds or YouTube's longer interval. Requests count against API quota. Uplink sends no moderator messages or Space details to YouTube.

The queue accepts text and Super Chat questions, including `？` and `؟`. It skips repeats, removes reported deletions and limits open questions to 100 overall and two per viewer. Replies omit viewer names and neutralize links and mentions. Viewer text can still include personal details. Disconnecting clears the queue. Replies already sent remain in Space history.

## Offline preview and checks

The preview prepares commands and pins a host cue. A blank or invalid number always copies `!yt queue`. Pin a blank cue to clear it. Closing the preview clears all fields.

This independent integration is not endorsed by YouTube. The [unaltered red SVG](icon.svg) comes from Google's [small-use YouTube Icons archive](https://developers.google.com/static/youtube/images/youtube-small-use-icons.zip), file `YouTube_ Icon 22px_RGB_ Red.svg`. The square PNG centers the mark on white. Review [YouTube branding guidelines](https://developers.google.com/youtube/terms/branding-guidelines) before distribution.

Run from the Team Plugins root with the locked Dart dependencies. The native provider is bound to the reviewed program hash. Update its Uplink fixture and hash together with any package change.

```sh
dart youtube-live/generate.dart
dart youtube-live/verify.dart
dart analyze --fatal-infos youtube-live
```
