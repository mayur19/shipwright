#!/usr/bin/env bash
# Checks that the Universal Links / App Links association files are served correctly.
# Usage: check-deep-links.sh <domain> [<domain> ...]   e.g. check-deep-links.sh example.com
# Requires: curl, python3. Read-only (HTTP GETs only).
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <domain> [<domain> ...]" >&2
  exit 2
fi

failures=0
tmp="$(mktemp -d)"
trap 'rm -rf "${tmp}"' EXIT

check_file() {
  local domain="$1" path="$2"
  local url="https://${domain}${path}"
  local body="${tmp}/body" headers="${tmp}/headers"
  local status ctype

  # No -L: association files must be served without redirects.
  if ! status=$(curl -sS -o "${body}" -D "${headers}" -w '%{http_code}' --max-time 20 "${url}"); then
    echo "FAIL ${url}: request failed"
    failures=$((failures + 1))
    return
  fi
  ctype=$(grep -i '^content-type:' "${headers}" | tail -n1 | tr -d '\r' | cut -d' ' -f2- || true)

  if [[ "${status}" != "200" ]]; then
    echo "FAIL ${url}: HTTP ${status} (must be 200 with no redirect)"
    failures=$((failures + 1))
    return
  fi
  if [[ "${ctype}" != application/json* ]]; then
    echo "FAIL ${url}: Content-Type '${ctype}' (must be application/json)"
    failures=$((failures + 1))
  fi
  if ! python3 -I -m json.tool "${body}" >/dev/null 2>&1; then
    echo "FAIL ${url}: body is not valid JSON"
    failures=$((failures + 1))
    return
  fi
  echo "OK   ${url}"
}

for domain in "$@"; do
  check_file "${domain}" "/.well-known/apple-app-site-association"
  check_file "${domain}" "/.well-known/assetlinks.json"
done

if [[ "${failures}" -gt 0 ]]; then
  echo "${failures} problem(s) found." >&2
  exit 1
fi
echo "All association files look correct. Still test on real devices."
