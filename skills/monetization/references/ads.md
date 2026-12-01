# Ads: setup that doesn't get you banned

## Mediation

- Start with one ad network and its built-in mediation. Add bidding partners later
  when traffic justifies it. Each extra SDK adds app size, privacy-label entries
  and crash surface.
- **Keep a second provider ready.** Integrate a fallback network (or an
  alternative mediation platform) behind a remote flag, tested in staging. An
  account suspension otherwise means zero revenue until an appeal, which may
  never succeed.
- Record the choice in an ADR. Check each network's current terms, payout
  thresholds and supported formats.

## Consent and privacy

- **EEA, UK (and Switzerland):** show a Google-certified consent management
  platform (Google UMP is free and built in) that implements the IAB TCF. Check
  the current Google EU User Consent Policy for which regions need what.
- **US states:** check the current state privacy-law requirements (e.g. opt-out
  of sale/sharing) and whether your consent SDK supports them.
- **iOS ATT:** if you or any SDK tracks users across apps (including personalised
  ads that use the IDFA), show the ATT prompt first, with a clear purpose string. If
  the user declines, serve non-personalised ads. Don't gate app features on the answer.
- **Children:** if the audience includes children, ads must follow the families
  / kids rules (certified networks, no personalised ads). The `compliance` skill decides this.
- Update the privacy policy, App Privacy label and Data safety form with what the
  ad SDKs collect (the `compliance` skill does this).

## Test ads, everywhere except prod

- Dev and staging builds use the network's **published test ad unit IDs** (copy
  them from the official docs; don't type them from memory). Prod uses real IDs.
  Wire them through the build flavor / environment config so a staging build can't
  carry live IDs.
- Register every team device as a **test device** too, so a mistakenly live ID
  still serves test ads.
- **Never click your own live ads, and never ask friends, family or testers to.**
  Ad networks detect invalid traffic, and suspensions for it are often permanent
  and can't be appealed successfully. Tell testers on Play internal/TestFlight
  the same thing if they get a prod build.

## Kill switch and caps

- A remote flag per placement (`ads_enabled`, `ads_interstitial_enabled`, ...)
  through the `feature-flags` setup, defaulting to **off** if config can't be
  fetched on first launch. You must be able to stop all ads in minutes without a release.
- Frequency caps: minimum seconds between interstitials, none during the first
  session or onboarding, none right after a purchase. Make caps remote-configurable.

## Placement

- No ads next to buttons, in scrolling lists where taps land, or where a layout shift
  moves an ad under the finger. Accidental clicks count as invalid traffic.
- Interstitials only at natural breaks (level end, after saving), never on app
  open or while the user is mid-task. Check the network's current placement policy.
- Rewarded ads: always optional, always clearly labelled with the reward.
- A "remove ads" purchase should remove all non-rewarded formats immediately and
  survive reinstall (entitlement on the server).

## app-ads.txt

- Put [../templates/app-ads.txt](../templates/app-ads.txt) at the root of the
  **developer website** listed in both store listings
  (`https://<domain>/app-ads.txt`), with one line per network/seller, copied
  from each network's console.
- The domain must match the store listing's developer website exactly. Check
  the ad network console for the verification result. It can take a day or more to crawl.
