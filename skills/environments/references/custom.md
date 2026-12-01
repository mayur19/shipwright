# Custom backend: one deployment per environment

## Shape

- One isolated deployment per environment: separate service, database, storage
  bucket, queues and secrets. Ideally a separate cloud project or account per
  environment, so IAM mistakes in dev can't touch prod.
- Infrastructure as code (whatever the team already uses) so dev, staging and
  prod are built from the same definitions with different variables.
- Base URLs per environment (`api.dev.<domain>`, `api.<domain>`), injected into
  the app build per flavor/scheme/profile.

## Public vs secret

- Public in the app: base URL, a public client ID, a publishable key for third-party SDKs.
- Secret: database credentials, signing keys for tokens, third-party API secrets,
  webhook secrets, store server API keys. Keep them in the cloud's secret manager,
  inject them at runtime, and rotate them on a schedule. Anything compiled into
  the app is public, however it is obfuscated.

## Minimum per environment

Auth (prefer a managed identity provider), input validation, rate limiting,
structured logs, health check endpoint, automated backups with a **tested**
restore (prod), and separate credentials per environment.

## Access

Developers deploy to dev freely; staging and prod deploy only through CI with
reviewed changes. Agents never hold prod credentials.
