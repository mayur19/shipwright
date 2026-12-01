# Admin console security checklist

## Headers and CSP

- Copy [../templates/security-headers.ts](../templates/security-headers.ts)
  and return it from `headers()` in `next.config.ts` for `source: "/:path*"`.
- Start with the CSP in the template, open the console, and fix every
  violation in the browser console by allowing **specific** origins (your
  backend's auth and API domains). Never fall back to `*`.
- If inline scripts break, the Next.js docs have a nonce-based CSP guide that
  generates a nonce per request in the proxy/middleware. Use it rather than adding
  `'unsafe-inline'` for scripts. Check the current guide ("Content Security
  Policy" in the Next.js docs).
- `X-Robots-Tag: noindex, nofollow` plus a `robots.txt` that disallows everything.

## Rate limiting

Serverless instances share no memory, so an in-process counter doesn't work.
Use one of:

- the host's firewall / WAF rate-limit rules, if the plan has them (check
  pricing);
- a counter in the backend you already run (a Firestore doc or Postgres row
  keyed by `uid:action:window`, incremented in a transaction);
- a hosted key-value store (an added vendor, so record an ADR).

Limit at least: the session/sign-in route (by IP), and every write action (by
admin uid). Return a friendly "Too many requests, wait a minute" message.

## Server actions

- Every action: `requireAdmin()` → zod `safeParse` → do the work → audit.
- Validate IDs as well as bodies. A user id from a form is untrusted input.
- Don't return raw backend errors. Log the details on the server, and return a short message.
- Next.js checks the Origin header for server actions. If the console sits
  behind a proxy on another domain, configure `serverActions.allowedOrigins`
  narrowly (check the current option name in the docs).

## Secrets and bundle hygiene

- `server-only` import in every module that touches credentials.
- No `NEXT_PUBLIC_` prefix on anything secret.
- `scripts/check-client-bundle.sh` after every build, and in CI.
- Secrets per environment in the host's secret manager. Rotating a secret means
  updating it and redeploying, so write that in the runbook.

## Accounts

- MFA for every admin if the provider supports it.
- Short session lifetime; revocation checked on every request where the backend
  supports it.
- Remove access the day someone leaves (runbook step), and review the admin list
  every quarter (put it on the user's calendar, not in code).
