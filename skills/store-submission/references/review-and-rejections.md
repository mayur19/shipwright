# Review readiness and the rejection playbook

## Before submitting

- **Demo account:** if any feature needs login, a paywall, an invite code, a region
  or special hardware, give the reviewer a working way in. Create a dedicated
  reviewer account in **production**, with data already populated, and without
  one-time codes (or document a fixed code for that account only). Put the
  credentials in the console's review fields (Apple: App Review Information; Play:
  App content → App access). Never commit them. Test the login from a clean
  install the day you submit.
- **Review notes:** two lines on what the app does, the path to every gated
  feature, where purchases live, and anything non-obvious (background
  location reason, hardware, a feature that only works at certain times).
- **First purchases:** on Apple, new in-app purchases and subscriptions are
  submitted *with* an app version; attach them to the version in App Store Connect
  before submitting. If the paywall shows no products during review, the app is
  rejected. On Play, products must be active and the app must handle the review account.
- **Subscriptions:** paywall shows price, billing period, what's included, how to
  cancel, and working links to terms/EULA and privacy policy. Restore purchases
  works. The listing description includes the terms link (custom EULA) or relies
  on Apple's standard EULA as configured.
- **Backend live:** the reviewer hits production. Feature flags for unfinished
  features are off; nothing says "beta" or "test".
- **No placeholder content**, broken links, crashes on launch, or empty states
  without guidance.

## Common rejection causes (check these first)

| Cause | Fix |
|---|---|
| Privacy answers don't match SDK behaviour | Rebuild the SDK inventory; update the form; remove or configure the SDK. |
| No in-app account deletion | Add it (Settings → Account → Delete). Play also needs the web URL. |
| Paywall missing terms/EULA or privacy link | Add both links in the paywall and the listing. |
| IAPs not found / not submitted | Attach products to the version; check agreements, tax and banking are complete in the console. |
| Reviewer couldn't log in | Fresh demo account, no 2FA, tested on a clean install. |
| ATT prompt but no tracking, or tracking without ATT | Make code, inventory and form agree. |
| Purpose strings vague ("needs camera") | Say what the feature does with the data. |
| Crashes or broken flows on the reviewer's device class | Test on the oldest supported OS and on a tablet if supported. |
| Metadata issues (other brands, prices in screenshots, mentions of other platforms) | Edit the listing; most metadata-only rejections don't need a new build. |
| Minimum functionality / looks like a web wrapper | Show the native value in the notes; add the missing core features. |

## The playbook when rejected

1. **Read the message and the cited guideline or policy in full.** Open the
   current text on Apple's App Review Guidelines or the Play Developer Policy
   Center. Quote the exact clause in `status.md`.
2. **Reproduce** what the reviewer saw: same device class, OS version, account,
   region if mentioned. Screenshots in the message are evidence; read them.
3. **Decide:** fix the app, fix the metadata, or explain.
   - Fix whenever there is any real gap. This is almost always faster than arguing.
   - Explain only when the reviewer is factually wrong (for example they missed
     the deletion button). Then reply with the exact path, a screenshot or short
     screen recording, and no tone.
4. **Make the change**, in a ticketed PR if the project uses `issue-workflow`.
   Metadata-only fixes can usually be resubmitted without a new build.
5. **Reply** (Apple: Resolution Center in App Store Connect; Play: follow the
   policy email or the Policy status page) with: what you changed, where to see it,
   and the build number. Keep it short and factual.
6. **Resubmit.** If you disagree after a clear explanation, Apple has an appeal
   route to the App Review Board, and Play has an appeal form linked from the
   policy notice. Use them only with evidence, after one honest attempt to comply.
7. **Record** the rejection, the clause, the fix and the time it cost in
   `status.md`. Add the cause to `store/submission-checklist.md` so it never repeats.

## Expedited review

Apple offers an expedited review request for critical fixes (a crash affecting
many users, a security issue, a time-bound event). Use it sparingly and only for
real emergencies; `incident-runbook` lists it as a lever. Play has no equivalent
request form; plan buffers.
