# Universal Links and Android App Links

Links like `https://<domain>/invite/abc` open the app if it is installed, and
the web page otherwise. They need the domain to vouch for the app (a file on
the site) and the app to claim the domain (entitlement / manifest).
Custom URL schemes (`myapp://`) are not a substitute: anyone can claim them, and they
don't fall back to the web. Don't build on discontinued link services such as
Firebase Dynamic Links (shut down). If you need deferred deep links (survive the
install), choose a maintained provider and record an ADR.

## The domain side

Serve both files over **HTTPS, with no redirects, at exactly these paths**:

- `https://<domain>/.well-known/apple-app-site-association` (no file extension,
  `Content-Type: application/json`). Template:
  [../templates/apple-app-site-association](../templates/apple-app-site-association).
  `appIDs` = `<TeamID>.<bundleId>` for each environment you want linked. List
  the `components` paths the app handles and exclude the rest.
- `https://<domain>/.well-known/assetlinks.json` (`Content-Type:
  application/json`). Template: [../templates/assetlinks.json](../templates/assetlinks.json).
  Include the SHA-256 of **every** signing certificate that installs the app:
  the **Play App Signing** key (from Play Console → App integrity; this is the one
  store users get), the upload key, and debug/staging keys if those builds should
  verify too. Missing the Play signing key is the most common reason App Links
  work in testing and fail in production.

Hosting notes: static hosts may need a rule to serve the extension-less AASA file
as JSON and to not rewrite `/.well-known/*` into the SPA. Apple fetches AASA
through its CDN, so changes can take time to appear on devices. Check Apple's
"Supporting associated domains" doc for the developer-mode bypass.

## The app side

### Flutter

- iOS: add the Associated Domains capability (`applinks:<domain>`) to the
  Runner target (`Runner.entitlements`).
- Android: an `<intent-filter android:autoVerify="true">` on the main activity
  with `VIEW`, `DEFAULT`, `BROWSABLE` and `<data android:scheme="https"
  android:host="<domain>" android:pathPrefix="/invite"/>`.
- Routing: Flutter's built-in deep linking with go_router, or a plugin such as
  `app_links`. Check the Flutter deep-linking docs for the
  `FlutterDeepLinkingEnabled` / `flutter_deeplinking_enabled` flag. It should be
  on for built-in handling and off when a plugin handles links.

### Expo

- `app.json` / `app.config.ts`: `ios.associatedDomains: ["applinks:<domain>"]`
  and `android.intentFilters` with `autoVerify: true`, `action: "VIEW"`,
  `data: [{ scheme: "https", host: "<domain>", pathPrefix: "/invite" }]`,
  `category: ["BROWSABLE", "DEFAULT"]`. Rebuild (config changes need a new native build).
- Expo Router maps URL paths to routes automatically. Check the Expo "Linking"
  and "iOS Universal Links / Android App Links" guides.

### Native

- iOS: Associated Domains capability; handle `onOpenURL` (SwiftUI) or
  `NSUserActivity` with `NSUserActivityTypeBrowsingWeb`.
- Android: the intent filter above; read `intent.data` in the activity / Compose
  navigation deep-link support.

## Per environment

Use the prod domain for prod builds, and a staging subdomain with its own files
for staging builds (different bundle IDs and signing keys). Never put staging app
IDs on the prod domain, or staging builds will capture prod links on testers' phones.

## Verify

- `scripts/check-deep-links.sh <domain>`: status 200, no redirect, JSON
  content type, valid JSON.
- Android: `adb shell pm verify-app-links --re-verify <package>` then
  `adb shell pm get-app-links <package>` should show the domain as verified.
  Google's Statement List Generator and Tester checks `assetlinks.json`.
- iOS: tap the link from Notes or Messages on a device (typing it into Safari
  doesn't trigger Universal Links). Long-press shows "Open in <App>".
- Every linked path, opened on a desktop browser, shows a real page with the store badges.
