# Vault

The Vault 1.0.1 marketplace package requests the native Uplink Vault feature in Uplink 0.14.5 or later. Marketplace ownership comes from the submitting account. The display name follows the store’s policy on reserved app names.

## Installation and use

1. After review, add **Vault** from **Plugins → User submitted**. Read the permission notice.
2. Open **Plugin settings → Uplink Vault** on a device with its own Uplink identity. Unlock using device biometrics or a configured Uplink App lock PIN on devices without biometrics.
3. Add a login, PIN, Wi-Fi password or private note. Use the generator for a random password or PIN. Items stay on the device. There is no recovery for a lost key or device.
4. Compare safety numbers with a friend over a trusted channel. Both people must mark the comparison on their devices. In a one-to-one chat choose **+ → Share secret**. You can also pick a saved item or collection in Vault.
5. Choose a recipient and a lifetime of ten minutes, one day or until revoked. One-time access is available for individual items. A one-time grant is spent on the first authorized request, even if the reply never arrives.
6. Keep Vault open on the sharing device while the recipient unlocks the card. The recipient also needs the reviewed plugin. A collection includes all its current and future items, up to twelve.
7. **Manage access** shows outstanding shares. Revoke each applicable grant, including any collection containing the item. Change the underlying password to invalidate copies someone already has.

The safe button and unlock improvements ship in Uplink. Where available, **Send anyway** places the selected value in normal chat history, which may be unencrypted. Vault cannot revoke these messages.

## Maintaining the listing

Use **Plugin settings → My submissions → Vault → Submit a new version** from the same Uplink account. Keep the ID `vault` and increment the version. The app signs submissions with the account key. On the web use a fresh one-time code from that same account. Never include credentials or vault files in an upload, screenshot, support request or reviewer note.

The manifest includes the PNG artwork. From the repository root run `dart run tool/build.dart` and `dart run tool/build.dart --check`.

[Core feature review notes](https://github.com/UplinkMessenger/Uplink/blob/main/docs/app/vault.md)
