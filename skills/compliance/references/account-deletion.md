# Account deletion

Required by Apple (App Store Review Guideline 5.1.1(v): apps that support account
creation must let users start deletion in the app) and by Google Play (in-app
**and** a web link, entered in the Data safety form). Read both current policy
pages before building, and record the dates.

## UX

- Settings → Account → **Delete account**, a few taps from the main screen.
  Hiding it behind support email only isn't enough for Apple.
- Explain what is deleted, what is kept and why (e.g. purchase records kept for
  tax law), and how long it takes.
- Re-authenticate before deleting (the backend may require a recent sign-in).
- **Active subscriptions:** tell the user that deleting the account doesn't
  cancel the store subscription, and link to the store's manage-subscriptions
  page. Deleting doesn't refund automatically.
- Confirm with a clearly labelled destructive button. Then sign out and show a
  completion message.

## Web deletion URL (Google requirement, good practice everywhere)

- A page at a stable URL (e.g. `https://<domain>/delete-account`) naming the
  app and developer, explaining the steps and what data is deleted/kept.
- Lets people request deletion without reinstalling: a sign-in-and-delete
  flow, or a form that sends a verified request (email confirmation link) into
  your queue. Never delete on an unverified email alone.

## Backend: delete everywhere

Write one server-side `deleteUser(userId)` job, used by the app, the web page and
the admin console:

1. Mark the account `pending_deletion` (if the user chose a grace period) and
   schedule the job; otherwise run it now.
2. Delete or anonymise: database records owned by the user, storage files,
   push tokens, search indexes, caches, and analytics/crash data where the SDK
   offers a user-deletion API.
3. Call third-party deletion APIs (support desk, email provider, attribution) listed in the inventory.
4. Keep only what a law requires, minimised and separated (e.g. transaction
   records), and say so in the policy.
5. Delete the auth account last, so a failure midway can be retried.
6. Log the deletion (user id hash, time, result) without keeping the deleted data.

### Per backend

- **firebase:** a callable Cloud Function (re-checks `request.auth`), deleting
  Firestore docs (recursive delete for subcollections), Storage files under the
  user's prefix, then `getAuth().deleteUser(uid)`. The "Delete User Data"
  Firebase extension is an option (check that it is still maintained).
- **supabase:** an Edge Function using the service role: delete rows (prefer
  `on delete cascade` foreign keys to `auth.users`), storage objects, then
  `auth.admin.deleteUser(id)`.
- **custom:** an authenticated endpoint plus a job queue; cascade deletes in the
  DB; the identity provider's delete-user API.

### Test

In staging: create a user with data in every table/collection and bucket, delete
it, then query each place and confirm nothing is left. Automate this as an
integration test if the backend emulator or local stack allows it.
