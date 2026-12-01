# iOS signing and App Store Connect access

Menu paths in App Store Connect and the Developer portal change; check Apple's
current help pages when a step doesn't match.

## 1. App Store Connect API key (preferred auth)

Why: an API key works without interactive 2FA, can be scoped and revoked, and is
what Fastlane, EAS, `xcodebuild` and `altool` all accept. An Apple ID with an
app-specific password is the fallback.

- The Account Holder or an Admin creates a **team key** in App Store Connect →
  Users and Access → Integrations → App Store Connect API. Give it the least role
  that can upload builds (check Apple's role table; "App Manager" is usually enough).
- Note the **Key ID** and **Issuer ID**. Download the `.p8` file: Apple lets you
  download it **once**.
- Store the `.p8` in the user's password manager. For CI, store it base64-encoded
  as a secret (`base64 -i AuthKey_<KEYID>.p8 | pbcopy` on macOS) next to the key ID
  and issuer ID. Never commit it; `.gitignore` already blocks `*.p8`.

## 2. Certificates and provisioning profiles

| Method | Choose when | How |
|---|---|---|
| **Fastlane `match`** | Fastlane path; more than one machine or CI | `fastlane match init` (git repo, Google Cloud or S3 storage), then `fastlane match appstore` once from a trusted machine to create the distribution cert + profile. CI uses `match(type: "appstore", readonly: true)` and `MATCH_PASSWORD` to decrypt. |
| **Xcode automatic signing** | solo, local builds only | Signing & Capabilities → Automatically manage signing, team selected. For command-line exports pass `-allowProvisioningUpdates` with the API key flags (`-authenticationKeyPath`, `-authenticationKeyID`, `-authenticationKeyIssuerID`). |
| **EAS credentials** | `expo` | `eas credentials` (or let `eas build` create them on first run). EAS stores the cert and profile; you can download a backup. |

Rules:

- One distribution certificate per team is plenty; Apple limits how many can exist.
  Creating new ones on every machine is how teams end up revoking each other's.
- Every target that ships needs a profile: app, widgets, notification service
  extensions, share extensions. Each has its own bundle ID under the app's ID.
- Capabilities (push, Sign in with Apple, App Groups, associated domains) must be
  enabled on the App ID *and* in the entitlements, or the build or the feature
  fails. Regenerate profiles after changing capabilities.
- `match nuke` revokes certificates for the whole team. Never run it without the
  user's explicit yes.

## 3. Export compliance (encryption declaration)

Every build asks whether the app uses encryption. Declare it in the Info.plist so
TestFlight builds don't sit waiting for the question:

```xml
<key>ITSAppUsesNonExemptEncryption</key>
<false/>
```

`false` means the app uses only exempt encryption (e.g. HTTPS/TLS through the
operating system). Ask the user: does the app implement its own or proprietary
cryptography, or ship crypto libraries for purposes beyond the exemptions? If yes,
or unsure, don't set `false`; read Apple's export compliance documentation and let
the user decide, because the answer is a legal declaration.

- Flutter / native: add the key to `ios/Runner/Info.plist` / the app's Info.plist.
- Expo: set `expo.ios.config.usesNonExemptEncryption` in the app config; EAS writes
  the key.

## 4. App record

The app must exist in App Store Connect (bundle ID registered, app record created)
before the first upload. `store-submission` fills in the listing later; for
TestFlight the record alone is enough. Internal testers need App Store Connect
access; external testing needs a short beta review.
