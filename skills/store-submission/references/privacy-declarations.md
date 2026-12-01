# Privacy declarations: inventory first, then forms

Both stores ask you to declare what data the app collects. The answer covers
**your code plus every SDK in the binary**. Reviewers and automated scanners
compare the declarations against network traffic, the privacy manifests and the
SDKs they detect. A mismatch is a rejection now or a removal later.

## 1. Build the SDK inventory

1. List shipped dependencies from the lockfile(s), not from memory:
   - Flutter: `pubspec.lock` (plus iOS `Podfile.lock` / Swift packages and Android Gradle dependencies pulled in by plugins)
   - Expo / React Native: `package-lock.json`, `yarn.lock` or `pnpm-lock.yaml`, plus `ios/Podfile.lock` after prebuild
   - Native: `Package.resolved` / `Podfile.lock` and the Gradle dependency tree (`./gradlew :app:dependencies`)
2. Skip build-only and test-only tools. Keep anything that runs in the app.
3. For each runtime SDK, open **its own** privacy / data-disclosure page (most
   large SDKs publish a "Data safety" or "App Privacy" guide) and record, with
   the URL and date:
   - data types collected (device IDs, advertising ID, IP-derived location, crash
     logs, diagnostics, usage/interaction, purchase history, contact info, ...)
   - purpose (app functionality, analytics, advertising, fraud prevention, personalization)
   - linked to the user's identity or not
   - used for **tracking** (combining with other companies' data for ads, or sharing with data brokers)
   - optional or required, and whether it can be turned off (consent)
   - whether data is encrypted in transit
4. Add your own collection: account fields, user content, purchases, analytics
   events and user properties (from the `observability` tracking plan), support email.
5. Write it to `store/sdk-inventory.md`. Re-run this whenever a dependency is
   added or upgraded: an SDK update can change what it collects.

Typical surprises: ads SDKs collect the advertising ID and coarse location and are
usually "tracking"; crash SDKs collect diagnostics and device IDs; analytics SDKs
collect app interactions and an install ID; auth collects email/user ID; payment
SDKs collect purchase history.

## 2. Apple App Privacy ("nutrition label")

- In App Store Connect, under App Privacy, declare each data type, its purposes,
  whether it's linked to the user, and whether it's used for tracking.
- If any row is "used for tracking", the app must request permission with App
  Tracking Transparency before tracking, and the Info.plist needs an
  `NSUserTrackingUsageDescription` string that honestly says what happens. If
  nothing tracks, don't add the prompt; an unneeded ATT prompt raises questions and
  lowers trust.
- Privacy policy URL is required for every app.

## 3. Apple privacy manifests and required-reason APIs

- The app target ships a `PrivacyInfo.xcprivacy` declaring: tracking (true/false),
  tracking domains, collected data types, and **required-reason APIs** it calls
  (`NSPrivacyAccessedAPITypes` with a reason code each, for example for
  UserDefaults, file timestamps, system boot time, disk space).
- Third-party SDKs on Apple's list of commonly used SDKs must include their own
  manifest (and a signature for binary SDKs). Upgrade any that don't.
- Look up Apple's current documentation on privacy manifest files and the
  required-reason API list at submission time, and record the date. The list and
  the enforcement rules have changed before.
- After an upload, read the email/console warnings from App Store Connect: missing
  reasons are reported per API.

## 4. Google Play Data safety form

- In Play Console → App content → Data safety, declare data **collected** and
  **shared** (sent to a third party), purposes, whether it's optional, encryption
  in transit, and whether users can request deletion.
- Play treats data an SDK sends to its vendor as collection by your app. Use the
  inventory, not just your own code.
- Accounts: if the app lets users create an account, Play requires an in-app
  deletion path **and** a web URL where users can request deletion without
  reinstalling the app. Enter that URL in the form. Check the current Play
  "account deletion requirements" help page.
- Also under App content: privacy policy, ads declaration (does the app contain
  ads), target audience and content, app access (demo credentials), content rating,
  and any special declarations (health, financial features, government, news).

## 5. Account deletion (both stores)

- If users can create an account, they must be able to start deletion from inside
  the app, easy to find (usually Settings → Account → Delete account). Signing out
  or "deactivate" doesn't count.
- Deletion removes the account and its personal data (keep only what law requires,
  and say so). If the app uses Sign in with Apple, revoke the token on deletion
  (check Apple's current docs for the REST revoke endpoint).
- Subscriptions continue to be billed by the store. Tell the user how to cancel
  before deleting.

## 6. Consent

Where the markets require it (for example consent for ads personalisation in
regions with privacy laws), the consent flow runs **before** the SDKs that need it
start collecting. The `compliance` and `observability` skills own the details.
Record here which SDKs wait for consent.
