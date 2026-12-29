# OBS for Uplink

Use [OBS 1.1.0](obs.uplinkplugin) with Uplink builds with native connections. Open OBS from Messages or call controls. The offline checklist helps you check notifications, in-app sounds and the OBS preview before you stream. Closing it clears your checks.

## Connect OBS Studio

Live monitoring requires a reviewed installation on desktop. The portable checklist cannot access OBS or credentials.

1. On the same computer, open **Tools → WebSocket Server Settings** in [OBS Studio 28 or later](https://obsproject.com/kb/remote-control-guide). Enable the server and authentication. Keep the generated password private and restrict incoming connections to this computer.
2. In Uplink’s OBS settings, enter the server port (usually `4455`) and WebSocket password. Never use your stream key. Connect to start monitoring.
3. Uplink shows local stream status and elapsed time. When OBS goes live, Uplink reminds you to silence notifications. **Dismiss reminder** applies to this stream only. Change notification settings yourself.
4. Keep notifications silent while OBS reconnects. **Unknown** means Uplink cannot verify the stream. Check OBS directly before restoring alerts. Disconnect in Uplink to stop monitoring.

Uplink reads [GetStreamStatus](https://github.com/obsproject/obs-websocket/blob/master/docs/generated/protocol.md#getstreamstatus) over an authenticated WebSocket to `127.0.0.1` about every two seconds while running. Brief transitions can be missed. This integration never controls OBS, changes system settings, reads chat, sends messages or publishes your activity.

## Source and checks

This independent integration is unaffiliated with the OBS Project. OBS, OBS Studio and the OBS Studio logo are trademarks of Wizards of OBS LLC. [icon.png](icon.png) uses the [official 128 px PNG](https://github.com/obsproject/obs-studio/blob/1aa92f2402ef4ef79c867e412a57ddc2f344e276/frontend/cmake/linux/icons/obs-logo-128.png) with ancillary metadata removed by the author kit’s `cleanPng`. The image data is unchanged.

From the Team Plugins root with the locked dependencies installed, run these checks.

```sh
dart obs/generate.dart
dart obs/verify.dart
dart analyze --fatal-infos obs
```

The desktop provider matches the reviewed program digest. A changed package needs a matching app update and review. In Uplink, run `flutter test --no-pub test/plugins/live/obs_test.dart` to exercise the provider against a simulated OBS server.
