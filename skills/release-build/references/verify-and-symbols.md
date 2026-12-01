# Verify artifacts and keep symbols

## The stale-artifact trap

Build tools reuse output folders and caches. A failed or partial build can leave
last week's AAB or IPA in place, or embed previously compiled code, and an upload
script picks up "the file in the output folder". The store accepts it if the
version code is new enough, and testers get old code under a new version number.
It happens to experienced teams; the defence is mechanical:

1. **Clean** the output folders before every release build (stack reference).
2. **Build from the release commit** with a clean working tree.
3. **Verify the artifact you are about to upload**, not the one you think you built:

   ```bash
   scripts/verify-artifact.sh path/to/app.aab --version 1.4.2 --build 57 \
     --expect-string "$(git rev-parse HEAD)"
   scripts/verify-artifact.sh path/to/App.ipa --version 1.4.2 --build 57
   ```

   It reads the version and build from inside the AAB manifest (via `bundletool`)
   or the IPA's `Info.plist`, fails if the file is older than the build session
   (default 2 hours), optionally checks a fingerprint string inside the binaries,
   and prints the SHA-256 to record. Copy the script into the repo's `scripts/`.
4. **Record the SHA-256** of every uploaded file in `status.md`.

`bundletool`: download the jar from its GitHub releases page (or install it with
a package manager) and set `BUNDLETOOL_JAR`. The `dump manifest` subcommand reads
the compiled manifest; check `bundletool help dump` if the output looks different.

The fingerprint check works when the string is stored as plain text in a binary
(a commit SHA compiled in as a constant usually is). Try it once on a known build;
if it can't be found, rely on version + build + age and fix the embedding later.

## Debug symbols

| Platform | File | Produced by | Upload to |
|---|---|---|---|
| iOS | dSYMs | archive (`*.xcarchive/dSYMs`) | crash reporter |
| Android | `mapping.txt` | R8/ProGuard on release builds | Play (with the bundle) + crash reporter |
| Android NDK | native debug symbols | Gradle (`debugSymbolLevel`) | Play + crash reporter |
| Flutter | `*.symbols` from `--split-debug-info` | `flutter build` | crash reporter (e.g. `firebase crashlytics:symbols:upload`) |
| Expo / RN | JS source maps | bundling during build | crash reporter (its Expo plugin) |

Rules:

- Upload symbols for **every** build that leaves the machine, including tester builds.
- Archive them per build (`symbols-<version>+<build>.zip`) somewhere durable and
  private; you need them to read crash reports from that build for as long as
  it's in use.
- Check one crash: send a test crash from a tester build and confirm the report
  shows file names and line numbers, not addresses.
