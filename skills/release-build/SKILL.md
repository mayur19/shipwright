---
name: release-build
description: Produces signed iOS and Android release builds and uploads them to TestFlight and the Google Play internal testing track. Sets up App Store Connect API key auth, certificates and profiles (fastlane match, Xcode automatic signing or EAS credentials), the export-compliance declaration, an Android upload key with Play App Signing and a safe keystore backup. Clean-builds every artifact, verifies the version, build number and fingerprint inside the AAB and IPA before upload, and uploads debug symbols (dSYMs, R8 mapping, Dart symbols). Offers Fastlane, EAS Build and Submit, or plain CLI, plus optional manually triggered GitHub Actions release workflows. Use when the user says "build the release", "sign the app", "upload to TestFlight", "upload to Play", "internal testing", "AAB", "IPA", "keystore", "code signing", "provisioning profile", "fastlane", "EAS build", "build number", or at the release phase.
license: MIT
metadata:
  version: "0.1.0"
  phase: release
---

# Release build

A release build is a signed binary the stores accept, built from a known commit,
carrying the right version, with symbols uploaded so crashes are readable. This
skill sets up signing once, then for every release produces clean builds, proves
they are the builds you meant, and uploads them to testers. Production promotion
happens later in `release-flow` and `store-submission`.

## Reads / writes

- Reads: `profile.yaml` (`stack.mobile`, `stack.backend`, `environments`,
  `ids.ios_bundle_id`, `ids.android_package`, `ids.repo`), `.product/workflow.md`
  (`## Releases`: tags, which branch or tag a build comes from), the app's version files.
- Writes: signing configuration in the app (never the secrets themselves),
  `fastlane/` or `eas.json` submit profiles, optionally `.github/workflows/release-*.yml`,
  a `docs/release-build.md` runbook (commands that worked, where each secret lives,
  without values), an ADR for the build path.
- Owns keys: `phases.release` (shared with `release-flow`; this skill sets `done`
  once a signed build has reached TestFlight **and** Play internal testing).

## Before you start

- If `.product/profile.yaml` is missing, tell the user to run the `start` skill.
- If `ids.ios_bundle_id` / `ids.android_package` are `null`, run `environments`
  first. The production IDs are permanent after the first upload.
- Accounts: an Apple Developer Program membership and a Google Play developer
  account must exist and be verified (the `start` accounts checklist). The app
  record must exist in App Store Connect and in Play Console. The **first** Play
  upload for a new app is done by hand in Play Console; the API can't create it.
- iOS builds need a Mac with Xcode, a macOS CI runner, or EAS Build (`expo`).
- Which commit? Builds come from the candidate tag or branch `release-flow`
  named, never from an uncommitted working tree. Check `git status` is clean and
  `HEAD` matches that commit.
- Secrets hygiene: confirm `.gitignore` blocks `*.jks`, `*.keystore`, `*.p12`,
  `*.p8`, `*.mobileprovision`, `key.properties` and service-account JSON before
  creating any of them.

## Ask the user

Ask in one message:

1. **Build path.** [Default by stack: `expo` → EAS Build + EAS Submit;
   `flutter` and `native` → Fastlane (one tool for signing, upload and symbols on
   both platforms). Alternative for all: plain CLI + upload tools, with fewer
   dependencies but more manual steps. Trade-offs in
   [references/build-paths.md](references/build-paths.md).]
2. **Where builds run.** [Recommend: locally on the user's machine first, so
   signing problems are visible; add the manual GitHub Actions release workflow
   afterwards if they want hands-off builds. macOS CI minutes are expensive.]
3. **iOS signing method.** [Fastlane path: `match` with a private git repo or
   cloud bucket, so every machine and CI shares one certificate. Solo and local
   only: Xcode automatic signing is fine. EAS: let EAS manage credentials.]
4. **Where the Android upload keystore backup lives** (password manager with file
   attachments, or an encrypted vault the user controls). [Required; not git.
   Losing it means an upload-key reset through Google support, which blocks
   releases until it's done.]
5. **Crash reporter for symbols** (from `observability`, if already chosen).
   [If none yet, still keep the symbols from every build so they can be uploaded later.]

## Steps

**One-time setup**

1. **iOS signing and API key.** Follow [references/ios-signing.md](references/ios-signing.md):
   create an App Store Connect API key (preferred over Apple ID + app-specific
   password: no 2FA prompts, revocable, works in CI), set up certificates and
   profiles with the chosen method, and add the export-compliance key
   (`ITSAppUsesNonExemptEncryption`) to the Info.plist after asking the user how the
   app uses encryption.
2. **Android signing.** Follow [references/android-signing.md](references/android-signing.md):
   generate an upload key, enrol in Play App Signing (Google holds the app signing
   key; you hold only the upload key), wire signing from an untracked
   `key.properties` or environment variables, **back up the keystore and both
   passwords** where the user chose, and verify the backup opens. Create a Play
   service account for uploads with the least access needed.
3. **Stack setup:** `flutter` → [references/flutter.md](references/flutter.md);
   `expo` → [references/expo.md](references/expo.md); `native` →
   [references/native.md](references/native.md). Fastlane users also use
   [templates/Fastfile](templates/Fastfile) and [references/fastlane.md](references/fastlane.md).

**Every release build**

4. **Build number check.** The build number must be higher than every build ever
   uploaded to that store (rejected and expired ones count). Read the latest
   TestFlight build and the highest Play version code, compare with the version
   files, and stop if git isn't ahead (`release-flow` owns the bump).
5. **Clean build from the release commit.** Delete previous outputs first (the stack
   reference gives the clean command) and build release artifacts: AAB for Play,
   IPA for the App Store. Old artifacts sitting in the output folder are the classic
   way to upload last week's code under this week's version number.
6. **Verify each artifact before upload** with
   [scripts/verify-artifact.sh](scripts/verify-artifact.sh): version, build
   number, age, and (recommended) a fingerprint such as the commit SHA embedded at
   build time. Don't upload anything that fails; clean and rebuild instead. Details
   in [references/verify-and-symbols.md](references/verify-and-symbols.md).
7. **Keep and upload debug symbols:** iOS dSYMs, Android R8/ProGuard
   `mapping.txt`, and Dart symbol files when using `--split-debug-info`. Upload them
   to the crash reporter and archive them with the build, named by version and
   build. Without them, production crash reports are unreadable addresses.
8. **Upload to testers:** IPA → TestFlight, AAB → Play **internal testing** track.
   Use the chosen path's upload command from the stack reference. Upload only after
   the user confirms, showing file, version, build, SHA-256 and destination.
9. **Confirm processing.** TestFlight builds go through processing (and export
   compliance if not declared) before testers can install; Play internal releases
   are available within minutes once the release is rolled out on the track. Check
   both consoles (or the APIs) and report the state.
10. **Optional CI release workflows.** If the user wants them, copy the matching
    template (`release-flutter.yml`, `release-native.yml` or `release-eas.yml`) from
    `templates/workflows/` following [references/ci-release.md](references/ci-release.md):
    manual `workflow_dispatch` only, a protected GitHub *environment* holding the
    signing secrets, and the same verify step before upload.
11. **Write `docs/release-build.md`:** the exact commands that worked, where each
    secret and backup lives (names, not values), and how to rotate them.

## Confirm before

- Every upload to TestFlight or Google Play (show file, version, build, SHA-256, track).
- Creating or revoking App Store Connect API keys, certificates, profiles or a Play
  service account; running `match` in a mode that creates or nukes certificates.
- Enrolling in Play App Signing or requesting an upload-key reset (both are
  hard to undo).
- Adding secrets to GitHub (repository or environment) and creating environments.
- Paid build services (EAS paid tiers, extra macOS minutes).
- Pushing any commit (signing config, workflow files).

## Done when

- A signed IPA from the release commit is in TestFlight and processed, and a
  signed AAB is on the Play internal testing track, both with the intended version
  and build (verified by the script before upload).
- Symbols for both builds are uploaded to the crash reporter (or archived, if none yet).
- The upload keystore and its passwords are backed up outside git, and the user
  confirmed they can open the backup.
- `git ls-files` shows no keystore, `.p8`, `.p12`, profile or service-account JSON.
- `docs/release-build.md` exists and lists where every secret lives.

## Record

- `profile.yaml`: `phases.release: done` once both uploads succeeded.
- ADR (via `decision-record`): build path, signing method, where builds run.
- `status.md`: version + build uploaded, commit SHA, artifact SHA-256s, symbol upload
  status, TestFlight/Play state, where the keystore backup is (location, not contents).

## Next

`release-flow` for QA and promotion. Before the first production release: the
operate phase (`observability`, `feature-flags`, `incident-runbook`), then
`monetization` and `compliance`, then `store-submission` for review, listings and
production rollout.
