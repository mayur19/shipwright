# In-app rating prompt

Use the native APIs only. The OS decides whether the prompt actually shows
(both platforms enforce quotas), so never show a "Rate us" button that calls the
API and expects a dialog every time. Never ask for a specific star rating, and
never give anything in exchange for a rating.

## When

- After a **positive moment** in the core loop (task completed, streak
  reached, level won), at least a few sessions in. Never on first launch, during
  onboarding, after an error, during a purchase, or mid-task.
- Your own throttle on top of the OS: e.g. at most once per few months and only
  for users who completed the loop N times. Store the last-asked time locally.
- A separate, always-visible **Send feedback** item in settings gives unhappy users
  somewhere to go. Don't show a pre-prompt that sends happy users to the store and
  unhappy users elsewhere if current store policy treats that as review gating
  (check the current policy wording).

## APIs per stack

- **flutter:** the `in_app_review` package. `InAppReview.instance.isAvailable()`,
  then `requestReview()`. `openStoreListing()` for an explicit "Rate on the
  store" link in settings.
- **expo:** `expo-store-review`. `StoreReview.isAvailableAsync()`,
  `StoreReview.requestReview()`. `StoreReview.storeUrl()` for a settings link.
- **native iOS:** SwiftUI `@Environment(\.requestReview)` and call
  `requestReview()`; UIKit `AppStore.requestReview(in: windowScene)` (or
  `SKStoreReviewController` on older OS versions; check current availability).
  For a settings link, open the App Store URL with `?action=write-review`.
- **native Android:** Play In-App Review API: `ReviewManagerFactory.create(context)`,
  `requestReviewFlow()`, then `launchReviewFlow(activity, reviewInfo)`. Continue
  the app flow when it completes, whatever happened (you aren't told whether a review was left).

## Testing

- iOS: in development builds, the prompt always shows. In TestFlight it never
  shows. Check Apple's current behaviour notes.
- Android: use internal app sharing or internal testing with a real account. The
  quota means it may not show twice. Google's `FakeReviewManager` exists for unit tests.
