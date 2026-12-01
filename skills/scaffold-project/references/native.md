# Native scaffold (SwiftUI + Kotlin/Compose)

Two codebases, one product. Keep the same feature names and folder shapes on both
sides so a feature can be reviewed side by side. Check the current stable Xcode and
Android Studio versions, plus the minimum OS versions the user wants to support,
and record them with the date.

Recommended repo layout: `ios/` and `android/` at the root, with shared docs and
`.product/` above them.

## iOS (SwiftUI)

### Create

Xcode has no supported command-line "new app project" command. Ask the user to
create it (or create it with them, step by step):

- Xcode → File → New → Project → iOS → App.
- Interface: SwiftUI. Language: Swift. Testing: include tests.
- Organization identifier: the reverse-DNS base. Product name: the app name.
- Save into `ios/`. Don't let Xcode create a separate git repository; the repo
  already exists or will be created by `git-strategy`.

If the team prefers a generated project file (fewer merge conflicts in
`project.pbxproj`), a project generator is an option. It's a third-party tool, so
record it in an ADR.

### Pure core module

A local Swift package with no SwiftUI/UIKit import:

```bash
mkdir -p ios/Packages/<Name>Core && cd ios/Packages/<Name>Core
swift package init --type library --name <Name>Core
swift test --enable-code-coverage
```

Add it to the app target via Xcode (File → Add Package Dependencies → Add Local).
Guard with a check: `! grep -rn "import SwiftUI\|import UIKit" ios/Packages/<Name>Core/Sources`.
Read coverage with `xcrun llvm-cov report` (or `export -format=lcov` to reuse
the LCOV script); see `swift test --help` for the profile path.

### Conventions

- Immutable models: `struct` with `let` properties; update by creating a modified copy.
- Typed errors: return `Result<Success, DomainError>`, or use typed throws
  (`throws(DomainError)`) if the project's Swift version supports it. Make
  `DomainError` an `enum`.
- Strict checks: turn on Swift strict concurrency checking (complete) and
  "Treat Warnings as Errors" for the app target. SwiftLint is the common linter
  (third-party, record in ADR).
- Localization: String Catalogs (`Localizable.xcstrings`). Use `String(localized:)`
  / `LocalizedStringKey`, never raw literals in views. Localize the app name with an
  `InfoPlist.xcstrings`.
- State: `@Observable` view models per feature. Navigation: `NavigationStack`.

## Android (Kotlin + Jetpack Compose)

### Create

Android Studio → New Project → "Empty Activity" (Compose). Language Kotlin, build
configuration language Kotlin DSL, package name = the reverse-DNS base, minimum
SDK = what the user chose. Save into `android/`. Android Studio's wizard is the
official creator; there is no supported CLI equivalent.

### Pure core module

A plain Kotlin/JVM Gradle module (`:core`) with no Android plugin and no Android
imports, so its tests run on the JVM in seconds:

```kotlin
// android/core/build.gradle.kts
plugins { kotlin("jvm") }
```

Include it in `settings.gradle.kts` and depend on it from `:app`. Check the
official Kotlin Gradle docs for the current plugin id and version catalog syntax.
For coverage, a JaCoCo or Kover report with a minimum-coverage verification rule
gives the gate.

### Conventions

- Immutable models: `data class` with `val` only; update with `copy()`. Use
  immutable collections in state.
- Typed errors: a `sealed interface DomainError` and a `Result`-style sealed return
  type (Kotlin's built-in `Result` carries only `Throwable`, so prefer your own).
- Strict checks: `allWarningsAsErrors` in the Kotlin compiler options, Android Lint
  with `warningsAsErrors`. ktlint or detekt are common (third-party, record in ADR).
- Localization: `res/values/strings.xml` plus `values-<lang>/strings.xml`; Android
  Lint flags hardcoded text (`HardcodedText`). Add a `locales_config` for per-app
  language if you ship multiple languages.
- State: one `ViewModel` per screen exposing an immutable `StateFlow` of UI state.

## Commands for README / AGENTS.md

```bash
# iOS
xcodebuild -scheme <Scheme> -destination 'platform=iOS Simulator,name=<Device>' test
swift test --package-path ios/Packages/<Name>Core

# Android
cd android && ./gradlew lint test :core:test assembleDebug
```

Confirm scheme and simulator names with `xcodebuild -list` and
`xcrun simctl list devices`.

## .gitignore additions

Use the Swift/Xcode and Android/Gradle ignores (Xcode `xcuserdata/`, `DerivedData/`,
`.build/`; Gradle `.gradle/`, `build/`, `local.properties`) and append the shared
secrets block.
