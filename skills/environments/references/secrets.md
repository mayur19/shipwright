# Secrets: what may be committed and what never is

The test: **would this value let someone act as us, or read or write data that
our rules don't already allow?** If yes, it's a secret. If it only identifies
which project an app talks to, it's public configuration.

| Item | Class | Where it lives |
|---|---|---|
| Firebase `google-services.json` / `GoogleService-Info.plist` / options file | public | git |
| Supabase URL + publishable (or legacy anon) key | public | git or build config |
| API base URLs, public client IDs, analytics IDs | public | git / build config |
| `.env` with any real value | secret by default | local only; commit `.env.example` |
| Service-account JSON (Firebase Admin, Google Cloud, Play publishing) | secret | secret manager / CI secret; prefer keyless federation |
| Supabase secret / service-role key, DB password | secret | server secrets / CI secret |
| Android upload keystore + passwords | secret | password manager + CI secret (base64); never git |
| iOS distribution certificate (`.p12`), App Store Connect API key (`.p8`) | secret | password manager + CI secret, or the build service's credential store |
| Third-party API secrets, webhook signing secrets | secret | server secret manager |

## Rules

1. `.gitignore` the secret patterns **before** the first commit (`scaffold-project`
   does this). Run `git ls-files` after every environment change to re-check.
2. Never print, echo or paste a secret into chat, logs, issues or PRs. Refer to
   secrets by name (`PLAY_SERVICE_ACCOUNT_JSON`), never by value.
3. Prefer keyless auth: runtime service accounts on the cloud, OIDC / Workload
   Identity Federation from GitHub Actions. A key that doesn't exist can't leak.
4. Separate credentials per environment. A dev credential must not work in prod.
5. Agents and CI get least privilege. Coding agents don't hold prod credentials.
   If the user hands one over for a single task, use it for that task only and
   tell them to revoke it afterwards.
6. If a secret is ever committed or pasted: treat it as leaked. **Rotate it
   first**, then clean history if needed. Deleting the file doesn't un-leak it.
   Turn on GitHub secret scanning and push protection (`git-strategy`).

## Recording

List each secret's **name and location** (never its value) in the Environments
section of `.product/workflow.md`, so the next person or agent knows where to
look and whom to ask.
