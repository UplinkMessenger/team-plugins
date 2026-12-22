# Uplink team plugins

Edit each plugin’s `manifest.json` here. The neighboring `.uplinkplugin` file contains the canonical bytes to load in Uplink or send for review.

| Plugin | Package | Host capability |
| --- | --- | --- |
| [Drop](drop/manifest.json) | [Download](drop/drop.uplinkplugin) | Native file transfer |
| [Share Location](sharelocation/manifest.json) | [Download](sharelocation/sharelocation.uplinkplugin) | Native location pins |
| [Vault](vault/manifest.json) | [Download](vault/vault.uplinkplugin) | Native vault |
| [Power Typing](power-typing/manifest.json) | [Download](power-typing/power-typing.uplinkplugin) | Scoped composer effects |
| [Personal Spaces](personal-spaces/manifest.json) | [Download](personal-spaces/personalspaces.uplinkplugin) | Private workspace collections in Uplink 0.14.9+ |
| [Lovart.ai](lovart/manifest.json) | [Download](lovart/lovart.uplinkplugin) | Reviewed MCP image generation in Uplink 0.15.19+ |

## Update a plugin

1. Install Dart 3.11 or later and run `dart pub get --enforce-lockfile`.
2. Edit the manifest, preserve its ID and increment its version. The three native entries select capabilities built into Uplink. Their names, minimum versions and core permissions are fixed by the host.
3. Run `dart run tool/build.dart`, then `dart run tool/build.dart --check`. Commit the manifest and the generated file together. CI verifies both.
4. Test in **Settings → Developer → Plugins in development**. Native entries require an approved installation before they can unlock a feature.
5. Submit the new file through the [marketplace](https://uplinkmessenger.com/plugins/). Confirm publisher, support and icon details in the submission form. Signed approval applies to the exact bytes reviewed. Changing this repository does not change live listings.

The lockfile records the SDK and dependency versions used to verify these packages. To adopt a new SDK, run `dart pub upgrade uplink_plugin_kit`, inspect the new versions, and repeat the build checks before committing the lockfile.

The initial Drop, Share Location and Vault packages match their listed version 1.0.0 hashes. Power Typing preserves its original package. Personal Spaces 1.0.1 uses the portable SDK’s `spaces` module. It keeps its previous ID and separates its format from visual effects.

See the [plugin SDK guide](https://github.com/UplinkMessenger/Uplink/blob/main/docs/plugin-sdk.md) and [author kit](https://github.com/UplinkMessenger/plugin-kit).
