---
name: compliance
description: Makes a mobile app legally and store-policy ready. Builds a data inventory of what is collected, why, and by which SDK, drafts a privacy policy and terms from it (not legal advice), adds in-app account deletion plus a web deletion URL, sets up data export and deletion handling for GDPR, UK GDPR and CCPA-style requests, consent, retention, age gating and kids/COPPA rules, and keeps the App Store privacy label, privacy manifest, Google Play Data safety form and encryption export answers consistent with the code. Also covers accessibility basics. Use when the user says "privacy policy", "terms of service", "GDPR", "CCPA", "account deletion", "data safety form", "privacy nutrition label", "privacy manifest", "COPPA", "is my app compliant", "export compliance", or at the monetize phase.
license: MIT
metadata:
  version: "0.1.0"
  phase: monetize
---

# Compliance

Stores reject apps, and regulators fine companies, mostly for things that are cheap to
get right up front: a privacy policy that doesn't match what the SDKs actually
collect, no way to delete an account, or a kids audience with adult ad SDKs. This
skill starts from the facts (a data inventory built from the code), generates
every legal page and store declaration from that one inventory, and builds the
deletion and request flows the stores require.

**This is not legal advice.** The agent drafts documents and checklists from
the inventory. Tell the user, every time a legal document is produced, to have a
qualified lawyer in their jurisdiction review it before relying on it.

## Reads / writes

- Reads: `profile.yaml` (`product.*`, `product.markets`, `stack.*`,
  `monetization.model`, `environments`), `.product/brief.md` (audience),
  `.product/validation.md`, dependency manifests in the app and backend.
- Writes in the user's repo: `docs/legal/data-inventory.md` (the single SDK and
  data inventory; `store-submission` and `observability` read it, none keeps a copy),
  `docs/legal/privacy-policy.md`, `docs/legal/terms.md`,
  `docs/legal/store-declarations.md`, `docs/legal/requests-runbook.md`, the
  deletion and export code, and a web deletion page.
- Owns keys: `phases.monetize`, shared with `monetization`.

## Before you start

- If `.product/profile.yaml` is missing, tell the user to run the `start` skill.
- If `product.markets` is `null`, ask which countries they will launch in.
  It decides which laws apply. `market-research` owns that key, so note the
  answer in `status.md` and suggest updating it there.
- Ideally run after `monetization`, `observability` and any analytics setup,
  because those add the most data-collecting SDKs. If they come later, this skill
  must be re-run (say so in `status.md`).
- Laws and store policies change often. For every rule you rely on, look up the
  current official source (regulator site, App Store Review Guidelines, Play
  Developer Policy Center) and record the URL and date in the inventory. Don't
  hardcode thresholds (revenue or user-count triggers, ages of consent, deadlines).

## Ask the user

1. **Legal entity and contact:** the name that appears as the data controller,
   a postal address if they want one published, and a privacy contact email.
   Recommended: a dedicated address such as `privacy@<domain>` that forwards to them.
2. **Audience:** could children use this app (under the local age of digital
   consent)? Is it aimed at them, mixed, or adults only? Recommended: if it's not
   for kids, say "not directed to children" and set the store age ratings to match.
   Mixed audiences are the hardest to get right.
3. **Where to host the legal pages:** recommended: on the product website
   (`/privacy`, `/terms`, `/delete-account`) at stable URLs that never change.
   Stores and reviewers link to them forever.
4. **Draft the documents?** Offer to draft the privacy policy and terms from
   the inventory as a starting point for their lawyer, or to fill in a generator
   or lawyer-provided text they already have.
5. **Deletion model:** delete immediately, or after a short grace period
   during which the user can cancel? Recommended: a short grace period (say so
   on screen), then hard deletion across all systems.

## Steps

1. **Build the data inventory.** Run
   [scripts/scan-dependencies.sh](scripts/scan-dependencies.sh) `<repo-root>`
   to list SDKs from the dependency manifests. Then read the code (auth, analytics
   events, crash reporting, purchases, ads, storage, push, the backend schema)
   and fill [templates/data-inventory.md](templates/data-inventory.md): each data
   type, purpose, the SDK or system that collects it, whether it's linked to the
   user, used for tracking, shared with third parties, where it's stored, retention, and
   legal basis. Check each third-party SDK's own privacy/data-disclosure page and
   cite it. Guide: [references/data-inventory.md](references/data-inventory.md).
2. **Decide what applies.** Use [references/regulations.md](references/regulations.md)
   with `product.markets` and the inventory: GDPR / UK GDPR, US state privacy
   laws, other markets' laws, and children's rules. Look up each one live. List
   the obligations in the inventory.
3. **Children and age.** If children could be in the audience, follow
   [references/children.md](references/children.md): COPPA and similar laws,
   Apple Kids Category, Google Play Families policy and target audience
   settings, age gating, and SDK restrictions. Flag any SDK in the inventory that
   isn't allowed for that audience.
4. **Draft the legal pages** (if the user agreed) from
   [templates/privacy-policy.md](templates/privacy-policy.md) and
   [templates/terms.md](templates/terms.md), filled only with facts from the
   inventory. Mark every place a lawyer must decide with `[[LAWYER: ...]]`.
   Put the "not legal advice" note at the top of each draft. If subscriptions
   exist, the terms must cover auto-renewal and cancellation.
5. **Account deletion.** Build in-app deletion and a web deletion URL following
   [references/account-deletion.md](references/account-deletion.md): reachable
   from settings in a few taps, deletes the account **and** its data across the
   backend, storage, analytics where possible, and third parties, tells users
   with active subscriptions how to cancel in the store, and is also available on
   a web page for people who uninstalled the app.
6. **Data requests (access/export, correction, deletion, opt-out).** Write
   `docs/legal/requests-runbook.md` from
   [templates/requests-runbook.md](templates/requests-runbook.md): how a request
   arrives, identity verification, the deadline (look it up per law), and the
   export format. Add a self-serve "Download my data" if feasible, or an admin
   console action (see `admin-dashboard`).
7. **Consent and retention.** Where the inventory says consent is the legal
   basis (non-essential analytics, personalised ads, marketing push), make sure
   nothing collects before consent and that consent can be withdrawn in settings.
   Implement the retention periods from the inventory as scheduled deletion
   jobs or TTL policies, not just words in a policy.
8. **Store declarations.** Fill [templates/store-declarations.md](templates/store-declarations.md)
   from the inventory, then follow [references/store-declarations.md](references/store-declarations.md):
   Apple App Privacy answers, the iOS privacy manifest (`PrivacyInfo.xcprivacy`,
   including required-reason APIs and third-party SDK manifests), Google Play
   Data safety form, age ratings, target audience, and encryption export
   compliance (`ITSAppUsesNonExemptEncryption`). Each answer must trace to an
   inventory row. A mismatch is grounds for rejection or removal.
9. **Accessibility basics.** Run the checklist in
   [references/accessibility.md](references/accessibility.md) on the core loop
   screens. Fix blockers (unlabelled buttons, text that doesn't scale, contrast,
   tap target size), and file the rest as issues.
10. **Publish and link.** Host the pages at the agreed URLs. Add them to: the app
    (settings + sign-up + paywall), both store listings (privacy policy URL,
    Play's account-deletion URL), and the website footer.
11. **Keep it current.** Add a line to the PR template or `CONTRIBUTING` in the
    user's repo: "New SDK or new data field? Update `docs/legal/data-inventory.md`
    and the store declarations." Re-run this skill before every release that adds an SDK.

## Confirm before

- Publishing the privacy policy, terms or deletion page to a public URL.
- Submitting or changing the App Privacy answers, Data safety form, age rating,
  target audience or export compliance answers in the store consoles.
- Deploying deletion or export code to staging and prod, and running any
  deletion against real user data.
- Sending any email to users (e.g. a policy-change notice).
- Creating issues (accessibility items and other follow-ups).
- Pushing this work to the remote.

## Done when

- `docs/legal/data-inventory.md` lists every SDK found by the scan and every
  backend collection/table holding personal data, each with purpose, retention
  and a cited source.
- Privacy policy and terms are live at stable URLs, marked as reviewed by a lawyer or
  explicitly "pending lawyer review" in `status.md`.
- Deleting a test account in staging removes its auth record, database rows/docs,
  storage files and push tokens (verified by querying), and the web deletion page works.
- Store declarations match the inventory row for row. The privacy manifest builds
  into the iOS app. Export compliance is answered.
- If children are in scope: every SDK is allowed for that audience, and the age gate works.
- Accessibility blockers on the core loop are fixed or ticketed.

## Record

- `profile.yaml`: `phases.monetize: done` only if `monetization` is also done
  (or the model is `free`); otherwise `in-progress`.
- `status.md`: URLs of the legal pages, laws considered and the dates checked,
  lawyer-review status, open items.
- ADR via `decision-record` for: audience/children decision, the deletion model,
  and any decision not to support a market because of compliance cost.

## Next

`monetization` if it hasn't run, then `store-submission` (distribution), which
fills the store forms from this inventory. Re-run `compliance` whenever an SDK or
data field is added.
