# Decision matrix

## Step 1: hard filters (any "yes" constrains the choice)

| Requirement | Effect |
|---|---|
| Watch app, CarPlay/Android Auto, widgets *as a core feature*, Live Activities as a core feature | **native** preferred. Flutter/Expo can do widgets and extensions, but the extension itself is written natively, so budget native work either way |
| Heavy real-time camera/video/audio processing or AR as the core experience | **native** |
| Team only knows TypeScript/React and must ship fast | **expo** unless a native filter applies |
| Highly custom, animated or game-like UI on both platforms with one small team | **flutter** |
| Strict data residency, on-prem, or an existing backend that must be kept | **custom** backend (or self-hosted Supabase) |
| Relational data with joins, reporting, transactions across many tables | **supabase** (Postgres) over Firebase |
| Offline-first sync with realtime updates and minimal server code | **firebase** (Firestore offline persistence) |
| Non-engineers must manage content, users or settings | add **nextjs** admin |

## Step 2: weighted fit (score each remaining option 1–5)

| Factor | Weight | flutter | expo | native |
|---|---|---|---|---|
| Matches team's current language | ×3 | Dart (easy from Java/Kotlin/Swift/TS) | TypeScript/React | Swift + Kotlin |
| One codebase for both platforms | ×2 | 5 | 5 | 1 |
| Custom/branded UI fidelity | ×2 | 5 | 4 | 4 |
| Platform-native look and feel | ×1 | 3 | 4 | 5 |
| Access to new OS features on day one | ×1 | 3 | 3 | 5 |
| Shares code/skills with a web admin | ×1 | 2 | 5 | 1 |
| Ship JS/asset fixes without store review (OTA) | ×1 | 2 | 5 (EAS Update, within store rules) | 1 |
| Hiring pool for maintenance | ×1 | check current market | check current market | check current market |

| Factor | Weight | firebase | supabase | custom |
|---|---|---|---|---|
| Data shape fit | ×3 | documents | relational | any |
| Speed to MVP (auth, DB, storage, push ready) | ×2 | 5 | 4 | 2 |
| Realtime + offline on mobile | ×2 | 5 | 3 | 2 |
| Portability / exit cost | ×2 | 2 | 4 (Postgres, open source) | 5 |
| Query flexibility and reporting | ×1 | 2 | 5 | 5 |
| Ops burden (lower is better → higher score) | ×1 | 5 | 4 | 2 |
| Cost predictability at scale | ×1 | per-operation pricing: model it | per-project/compute: model it | depends |

Treat the numbers as starting points, not truth. Adjust a cell when a live fact (step 3 of the skill) contradicts it,
and say so in `stack.md`.

## Step 3: combinations

| Combo | Why it pairs well | Known friction |
|---|---|---|
| flutter + firebase | first-party FlutterFire plugins; offline Firestore; Crashlytics, FCM and Remote Config in one console | NoSQL modelling discipline; Cloud Functions in TS/JS while the app is in Dart |
| flutter + supabase | official Dart client; SQL + row-level security | realtime/offline needs more work than Firestore |
| expo + supabase | TypeScript end to end; shares types with a Next.js admin | native modules need a dev build (not Expo Go) |
| expo + firebase | React Native Firebase is mature | needs a dev build / config plugins; two SDK families exist (web JS vs native), so pick the native one |
| native + firebase | first-class iOS and Android SDKs | two codebases to keep in sync |
| native + supabase | official Swift and Kotlin clients | check feature parity of the clients for what you need |
| any + custom | full control | you own auth, scaling, backups, security patches |

## Always included, whatever the stack

GitHub + GitHub Actions for source control and CI; crash reporting and analytics
(decided in `observability`); remote config / feature flags (decided in
`feature-flags`). These don't change the stack choice.
