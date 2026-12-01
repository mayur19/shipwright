#!/usr/bin/env bash
# Fails if secret-looking strings appear in the Next.js client bundle.
# Usage: check-client-bundle.sh [app-dir]   (run after `next build`)
set -euo pipefail

app_dir="${1:-.}"
static_dir="${app_dir}/.next/static"

if [[ ! -d "${static_dir}" ]]; then
  echo "No ${static_dir}. Run the production build first (e.g. pnpm build)." >&2
  exit 2
fi

# Patterns that must never reach a browser. Extend with your own env var names.
# A hit can be a library's own string rather than a key: open the file and check
# before you rewrite code, but never ship a real credential.
patterns=(
  'BEGIN PRIVATE KEY'
  'BEGIN RSA PRIVATE KEY'
  '"private_key"'
  '"type": *"service_account"'
  'service_role'
  'SUPABASE_SERVICE_ROLE_KEY'
  'FIREBASE_PRIVATE_KEY'
  'sk_live_'
  'sk_test_'
)

found=0
for pattern in "${patterns[@]}"; do
  if matches=$(grep -rIlE -- "${pattern}" "${static_dir}" 2>/dev/null); then
    echo "LEAK? pattern '${pattern}' found in:" >&2
    echo "${matches}" >&2
    found=1
  fi
done

if [[ "${found}" -ne 0 ]]; then
  echo "FAIL: secret-looking strings in client bundle. Move that code behind 'server-only'." >&2
  exit 1
fi

echo "OK: no secret-looking strings in ${static_dir}"
