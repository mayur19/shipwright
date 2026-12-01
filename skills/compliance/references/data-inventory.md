# Building the data inventory

The inventory is the single source of truth. The privacy policy, the App Store
privacy label, the privacy manifest and the Play Data safety form are all
generated from it. Get it right once, and the rest is copying.

## Sources to read

1. **Dependency scan:** `scripts/scan-dependencies.sh` lists packages from
   `pubspec.yaml`, `package.json`, `Podfile.lock`, `Package.resolved`,
   Gradle files and the backend's manifests. Every analytics, crash, ads,
   attribution, purchase, auth, messaging or support SDK becomes a row.
2. **Each SDK's disclosure page:** most major SDKs publish "data disclosure"
   or "privacy label guidance" pages for Apple and Google forms. Cite them with a date.
3. **Your own code:** sign-up fields, profile fields, user-generated content,
   analytics events and their parameters (look for user IDs and free text),
   crash custom keys and logs (often leak emails), location use, contacts/photos
   access, push tokens, device identifiers, IP addresses in server logs.
4. **Backend schema:** every collection/table with personal data, storage
   buckets, logs, backups, and the admin audit log.
5. **Permissions:** `Info.plist` usage descriptions and `AndroidManifest.xml`
   permissions. Each one implies data collection.

## For each row, decide

- **Data type** using the store categories (contact info, identifiers, usage
  data, diagnostics, purchases, location, user content, ...). Map to both Apple's
  and Google's category names.
- **Purpose:** app functionality, analytics, product personalisation, advertising,
  fraud prevention/security, account management, developer communications.
- **Linked to the user?** (Apple) / **collected vs shared** (Google: shared means
  sent to a third party, with exceptions; check the current definitions).
- **Tracking?** (Apple definition: linking with third-party data for ads or
  sharing with data brokers). If yes, ATT is required.
- **Optional or required** for the user.
- **Legal basis** (GDPR markets): contract, consent, legitimate interest, legal obligation.
- **Retention:** a number and a mechanism ("90 days, Firestore TTL policy").
- **Processor:** the vendor, its region, and whether a data processing agreement
  is accepted (most vendors have one to accept in their console).

## Common misses

- Crash reporting collects device IDs and can capture personal data in logs.
- Analytics SDKs collect an app-instance ID and IP-derived location by default.
- Push tokens are identifiers.
- Purchase SDKs collect purchase history.
- Server request logs keep IP addresses.
- Support/email tools hold names and emails.
- Encrypted in transit does **not** mean "not collected".
