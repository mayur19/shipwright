# Mobile framework profiles

Versions, minimum OS levels and tooling details change. Check the official docs
during the live-facts step. This file describes stable characteristics only.

## Flutter (`stack.mobile: flutter`)

- **What it is:** Google's UI toolkit. Dart language. Draws its own UI with its
  own rendering engine, so it looks identical on both platforms.
- **Choose when:** one small team, both platforms, custom/branded or animated UI,
  games or game-like apps, consistent pixel-perfect design.
- **Avoid when:** the app must feel exactly native everywhere, or depends on many
  brand-new OS APIs on day one.
- **Native escape hatch:** platform channels / FFI to Swift and Kotlin; iOS and
  Android extensions (widgets, share extensions) are written natively.
- **What Shipwright sets up:** flavors per environment, `flutter analyze` + tests in
  CI, Fastlane or CLI-based signing and upload.
- **Costs to watch:** app size is larger than native; plugin quality varies. Check
  each plugin's publisher, last release and platform support.

## React Native with Expo (`stack.mobile: expo`)

- **What it is:** React Native (JS/TS rendering native views) plus Expo's tooling:
  managed native project generation, config plugins, EAS Build/Submit/Update.
- **Choose when:** the team knows TypeScript/React; sharing code, types or
  people with a Next.js web admin; wanting over-the-air updates for JS-only fixes.
- **Avoid when:** the core experience is heavy native media/AR, or the team has
  no JS experience and strong native skills.
- **Native escape hatch:** Expo Modules API / config plugins; use a development
  build (not Expo Go) once you add custom native code.
- **What Shipwright sets up:** `app.config.ts` with environment variants, EAS
  profiles per environment, TypeScript strict mode, ESLint, Jest, CI.
- **Costs to watch:** EAS cloud builds have free and paid tiers. Check the current
  pricing. Local builds (`eas build --local` or plain Xcode/Gradle) are free.
  OTA updates must follow store rules: fixes and tweaks are fine, changing the
  app's primary purpose without review is not.

## Native: SwiftUI + Kotlin/Jetpack Compose (`stack.mobile: native`)

- **What it is:** two apps, each in the platform's own language and UI framework.
- **Choose when:** deep OS integration is the product (watch, CarPlay, widgets,
  health, AR, background processing, media), maximum performance or platform
  feel, or the team already has iOS and Android engineers.
- **Avoid when:** one or two people must ship both platforms fast.
- **Sharing logic:** Kotlin Multiplatform can share business logic while keeping
  native UI. Treat it as an advanced option and record it in an ADR if chosen.
- **What Shipwright sets up:** Xcode schemes/configurations and Gradle product
  flavors per environment, SwiftLint/ktlint, XCTest/JUnit, CI on macOS + Linux runners.
- **Costs to watch:** about twice the feature work and twice the QA. CI needs macOS
  runners for iOS (billed at a higher rate on GitHub Actions; check current rates).
