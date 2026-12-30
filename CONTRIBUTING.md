# Uplink team plugins

Edit each plugin’s `manifest.json` here. The neighboring `.uplinkplugin` file contains the canonical bytes to load in Uplink or send for review.

| Plugin | Package | Host capability |
| --- | --- | --- |
| [Torrents](torrents/manifest.json) | [Download](torrents/torrents.uplinkplugin) | Public v1 BitTorrent on direct desktop builds of Uplink 0.17.2+ |
| [Drop](drop/manifest.json) | [Download](drop/drop.uplinkplugin) | Native file transfer |
| [Share Location](sharelocation/manifest.json) | [Download](sharelocation/sharelocation.uplinkplugin) | Native location pins |
| [Vault](vault/manifest.json) | [Download](vault/vault.uplinkplugin) | Native vault |
| [Power Typing](power-typing/manifest.json) | [Download](power-typing/power-typing.uplinkplugin) | Scoped composer effects |
| [Personal Spaces](personal-spaces/manifest.json) | [Download](personal-spaces/personalspaces.uplinkplugin) | Private workspace collections in Uplink 0.14.9+ |
| [Lovart.ai](lovart/manifest.json) | [Download](lovart/lovart.uplinkplugin) | Reviewed MCP image generation in Uplink 0.15.19+ |

## Streaming tools in development

| Tool | Local package | Native connection |
| --- | --- | --- |
| [Twitch](twitch/README.md) | [Download](twitch/twitch.uplinkplugin) | One go-live announcement per stream and Space |
| [YouTube Live](youtube-live/README.md) | [Download](youtube-live/youtubelive.uplinkplugin) | Private moderator queue for public viewer questions |
| [OBS](obs/README.md) | [Download](obs/obs.uplinkplugin) | Local stream monitor and notification reminder |

For these three tools, edit the plugin’s `generate.dart` and run it from the repository root to update the manifest and canonical package. Run the matching `verify.dart` after each change. Update the corresponding Uplink test fixture and reviewed program hash in the same change. See [verification](STREAMING.md) for local tests without credentials.

## Update a plugin

1. Install Dart 3.11 or later and run `dart pub get --enforce-lockfile`.
2. Edit the manifest, preserve its ID and increment its version. The native entries select capabilities built into Uplink. Their names, minimum versions and core permissions are fixed by the host.
3. Run `dart run tool/build.dart`, then `dart run tool/build.dart --check`. Commit the manifest and the generated file together. CI verifies both.
4. Test in **Settings → Developer → Plugins in development**. Native entries require an approved installation before they can unlock a feature.
5. Submit the new file through the [marketplace](https://uplinkmessenger.com/plugins/). Confirm publisher, support and icon details in the submission form. Signed approval applies to the exact bytes reviewed. Changing this repository does not change live listings.

The lockfile records the SDK and dependency versions used to verify these packages. To adopt a new SDK, run `dart pub upgrade uplink_plugin_kit`, inspect the new versions, and repeat the build checks before committing the lockfile.

The initial Drop, Share Location and Vault packages match their listed version 1.0.0 hashes. Power Typing preserves its original package. Personal Spaces 1.0.1 uses the portable SDK’s `spaces` module. It keeps its previous ID and separates its format from visual effects.

Torrents 1.0.0 requests only `core.torrents`. It contains no program, links or settings. To test a reviewed install, use a lawful test payload on an isolated network. Check that previewing a message contacts no peers, transfer requires consent, disabling the plugin stops transfers, and uploading to Files requires an explicit action. A direct Iroh Files transfer does not join BitTorrent. The magnet uses [Phosphor Icons](torrents/PHOSPHOR_LICENSE).

See the [plugin SDK guide](https://github.com/UplinkMessenger/Uplink/blob/main/docs/plugin-guides/plugin-sdk.md) and [author kit](https://github.com/UplinkMessenger/plugin-kit).
