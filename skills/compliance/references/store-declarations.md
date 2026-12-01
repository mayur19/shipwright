# Store declarations

All answers come from `docs/legal/data-inventory.md`. When the inventory
changes, these change in the same release.

## Apple

- **App Privacy** (App Store Connect → App Privacy): for each data type, whether
  it's collected, linked to the user, used for tracking, and the purposes. Include
  data collected by third-party SDKs.
- **Privacy manifest** `PrivacyInfo.xcprivacy`: declares collected data types,
  tracking domains, and **required-reason APIs** (e.g. UserDefaults, file
  timestamps, system boot time, disk space) with an approved reason code.
  Third-party SDKs on Apple's list must ship their own signed manifests. Update
  them to versions that do. Check the current required-reason API list and SDK list.
  - `flutter` / `native`: add the file to the Runner / app target in Xcode.
  - `expo`: set `ios.privacyManifests` in the app config so prebuild writes the file.
- **Age rating questionnaire:** answer honestly. Check for new questions when
  Apple updates it.
- **Export compliance:** if the app uses only exempt encryption (e.g. HTTPS via
  the OS), set `ITSAppUsesNonExemptEncryption` to `NO` in `Info.plist`
  (`expo`: `ios.config.usesNonExemptEncryption: false`). Otherwise answer the
  questions in App Store Connect and check the current US export rules (and the
  French declaration if distributing in France). Read Apple's "Complying with
  encryption export regulations" page.
- **ATT:** if any row says "tracking: yes", an ATT prompt and purpose string are required.

## Google Play

- **Data safety form** (App content → Data safety): data collected and shared,
  purposes, optional/required, encrypted in transit, and the **account deletion
  URL** plus whether users can request deletion of data without deleting the account.
- **Target audience and content:** age groups, and whether the app appeals to children.
- **Ads declaration:** whether the app contains ads.
- **Content rating** (IARC questionnaire).
- **Permissions declarations** for sensitive permissions (background location,
  SMS, all-files access, etc.), if used.
- **Advertising ID:** declare its use, and include or remove the `AD_ID`
  permission to match (check the current rule).

## Consistency check before each release

For each inventory row: present in the privacy policy? In Apple App Privacy?
In the privacy manifest (if applicable)? In the Play Data safety form? Record the
result in `docs/legal/store-declarations.md` with the date.
