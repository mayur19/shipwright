#!/usr/bin/env bash
# Verify a release artifact (.aab or .ipa) BEFORE uploading it: version, build
# number, freshness and an optional build fingerprint. Catches the "stale build"
# mistake, where an old artifact left in the output folder gets uploaded.
#
# Usage:
#   verify-artifact.sh <file.aab|file.ipa> --version <x.y.z> --build <n> \
#       [--max-age-minutes <m>] [--expect-string <text>]
#
#   --max-age-minutes  fail if the file is older than this (default 120)
#   --expect-string    fail unless this text (e.g. the git commit SHA you embedded
#                      at build time) appears inside the artifact's binaries
#
# AAB needs bundletool: either `bundletool` on PATH or BUNDLETOOL_JAR=/path/bundletool.jar
# (with java). IPA needs unzip and python3 (stdlib plistlib reads binary plists).
set -euo pipefail

usage() {
  sed -n '2,16p' "$0" >&2
  exit 2
}

[[ $# -ge 1 ]] || usage
artifact="$1"; shift
want_version=""
want_build=""
max_age=120
expect_string=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --version) want_version="${2:-}"; shift 2 ;;
    --build) want_build="${2:-}"; shift 2 ;;
    --max-age-minutes) max_age="${2:-}"; shift 2 ;;
    --expect-string) expect_string="${2:-}"; shift 2 ;;
    -h|--help) usage ;;
    *) echo "error: unknown argument: $1" >&2; usage ;;
  esac
done

[[ -f "$artifact" ]] || { echo "error: file not found: $artifact" >&2; exit 2; }
[[ -n "$want_version" && -n "$want_build" ]] || { echo "error: --version and --build are required" >&2; usage; }

fail=0
check() {
  local label="$1" got="$2" want="$3"
  if [[ "$got" == "$want" ]]; then
    echo "ok    $label: $got"
  else
    echo "FAIL  $label: got '$got', expected '$want'"
    fail=1
  fi
}

run_bundletool() {
  if command -v bundletool >/dev/null; then
    bundletool "$@"
  elif [[ -n "${BUNDLETOOL_JAR:-}" ]]; then
    java -jar "$BUNDLETOOL_JAR" "$@"
  else
    echo "error: bundletool not found (install it or set BUNDLETOOL_JAR)" >&2
    exit 2
  fi
}

case "$artifact" in
  *.aab)
    got_build=$(run_bundletool dump manifest --bundle="$artifact" --xpath=/manifest/@android:versionCode | tr -d '[:space:]')
    got_version=$(run_bundletool dump manifest --bundle="$artifact" --xpath=/manifest/@android:versionName | tr -d '[:space:]')
    check "versionName" "$got_version" "$want_version"
    check "versionCode" "$got_build" "$want_build"
    ;;
  *.ipa)
    plist_path=$(unzip -Z1 "$artifact" | grep -E '^Payload/[^/]+\.app/Info\.plist$' | head -n 1)
    [[ -n "$plist_path" ]] || { echo "error: no Payload/*.app/Info.plist in $artifact" >&2; exit 1; }
    read -r got_version got_build < <(unzip -p "$artifact" "$plist_path" | python3 -I -c '
import plistlib, sys
info = plistlib.loads(sys.stdin.buffer.read())
print(info.get("CFBundleShortVersionString", "?"), info.get("CFBundleVersion", "?"))
')
    check "CFBundleShortVersionString" "$got_version" "$want_version"
    check "CFBundleVersion" "$got_build" "$want_build"
    ;;
  *)
    echo "error: expected a .aab or .ipa file" >&2
    exit 2
    ;;
esac

age_minutes=$(python3 -I -c 'import os, sys, time; print(int((time.time() - os.path.getmtime(sys.argv[1])) // 60))' "$artifact")
if [[ "$age_minutes" -le "$max_age" ]]; then
  echo "ok    age: ${age_minutes} min (limit ${max_age})"
else
  echo "FAIL  age: ${age_minutes} min is older than ${max_age} min. Stale artifact? Clean and rebuild."
  fail=1
fi

if [[ -n "$expect_string" ]]; then
  # grep -c reads the whole stream (grep -q would exit early and, with pipefail,
  # turn unzip's SIGPIPE into a false failure).
  matches=$(unzip -p "$artifact" | LC_ALL=C grep -a -c -F "$expect_string" || true)
  if [[ "${matches:-0}" -gt 0 ]]; then
    echo "ok    fingerprint: found '$expect_string'"
  else
    echo "FAIL  fingerprint: '$expect_string' not found inside the artifact"
    fail=1
  fi
fi

if command -v shasum >/dev/null; then
  sha=$(shasum -a 256 "$artifact" | cut -d' ' -f1)
else
  sha=$(sha256sum "$artifact" | cut -d' ' -f1)
fi
echo "info  sha256: $sha"
echo "info  size: $(wc -c <"$artifact" | tr -d ' ') bytes"

if [[ "$fail" -ne 0 ]]; then
  echo "Artifact check FAILED. Do not upload."
  exit 1
fi
echo "Artifact check passed."
