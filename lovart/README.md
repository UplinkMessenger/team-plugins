# Lovart.ai

Make an image, sticker or reaction picture from a prompt. Lovart.ai 1.0.0 is an optional team plugin for Uplink 0.15.19 or newer. The package is for marketplace review. A repository checkout alone cannot authorize a connection.

## Connect

After installing the reviewed plugin, open **Plugin settings → Lovart.ai account**. On macOS, Windows or Linux with the Codex CLI installed, choose **Connect through Codex** and approve the Lovart account in the browser. On Android or desktop you can also use an MCP access token issued by Lovart. Never paste a cookie, private key or Codex credentials.

## Create

Choose **+ → Create with Lovart.ai** in a supported chat, or open the sticker or reaction picker. Choose a format, describe the picture and press **Generate**. Lovart receives your prompt and format instructions and can charge credits even if you dismiss the window. Preview the result, choose **Add to draft**, then send when ready. A reaction is a small image attachment. It does not increment the emoji count on a message.

Disconnect in plugin settings. To revoke a Codex grant, visit Connection Management in [Lovart](https://www.lovart.ai/home).

## Review

Attach the four PNGs in [screenshots](screenshots/) in filename order. The manifest records their SHA-256 hashes. These are captures of the plugin rendered with Uplink 0.15.19’s Flutter widgets. The composer uses a simulated connected session and unsent drafts. The account screen is signed out. No generated results or account details appear.

The manifest specifies Lovart’s HTTPS MCP endpoint, its authorization issuer, the public client identifier for the Codex CLI, the original Orbit cover and the Lovart logo. The host invokes Codex locally with a separate profile. It never uses that client ID for direct Uplink sign-in. There is no private key, direct sign-in client ID or embedded account token.

Only the `mcp.images` permission is requested. The generation tool is `generate_image`. A job may be checked with `get_task_status` or `get_task`. Media downloads are restricted to the configured domain and its subdomains, without credentials. Review the complete public profile and assets before approving the exact package. Uplink approved a branding exception for the Lovart.ai name and logo for this submission. Marketplace review is separate. Public listing is deferred.

## Verify

Run `dart run tool/build.dart --check` in the team repository. To preview the packaged artwork in a compatible Uplink checkout, run the following from `apps/uplink` with the absolute path to the canonical package.

```sh
flutter test --no-pub --update-goldens --dart-define=TEST_MCP_PACKAGE=/path/to/lovart.uplinkplugin test/mcp_image_panel_test.dart
flutter test --no-pub --dart-define=TEST_MCP_PACKAGE=/path/to/lovart.uplinkplugin test/mcp_image_codex_test.dart
```

The second command contacts the provider through Codex and stops before browser consent. Neither command sends a paid generation request.
