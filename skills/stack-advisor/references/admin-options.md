# Admin dashboard options

## None yet (`stack.admin: none`)

Use the backend provider's console (Firebase console, Supabase table editor) for
the first weeks. **Choose when** only engineers touch the data and there is
little content to manage. Revisit when a non-engineer needs access, or when
editing data by hand in the console starts causing mistakes.

## Next.js (`stack.admin: nextjs`)

- **What it is:** a React web app (App Router, TypeScript) that lets the team
  manage the product: content and catalog, users and support actions, remote
  config and feature flags, moderation, basic metrics.
- **Choose when:** non-engineers operate the product, there is a content or
  catalog workflow, support needs to look up and fix user state, or live-ops
  (promos, events, flags) must be changed without an app release.
- **Hosting:** match the backend. With Firebase, use Firebase App Hosting or any Node
  host. With Supabase, use Vercel or any Node host. Check current hosting free
  tiers and commercial-use terms.
- **Non-negotiables** (the `admin-dashboard` skill implements these): server-side auth with
  an admin role or claim, never trusting the client; every write goes through a
  server action or API route with validation; an audit log of who changed what;
  separate staging and prod deployments.
- **Shares well with:** Expo (TypeScript types and validation schemas) and
  Supabase (generated database types).
