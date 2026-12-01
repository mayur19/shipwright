#!/usr/bin/env bash
# Lists third-party dependencies from common manifests to seed the data inventory.
# Usage: scan-dependencies.sh [repo-root]
# Output: one "<manifest>: <dependency>" line per dependency. Read-only.
set -euo pipefail

root="${1:-.}"
if [[ ! -d "${root}" ]]; then
  echo "Not a directory: ${root}" >&2
  exit 2
fi

prune=(-name node_modules -o -name .git -o -name build -o -name Pods -o -name .dart_tool -o -name .next -o -name dist)

find_manifests() {
  # Skip dependency caches, build output and hidden dirs (.git, .symlinks, worktrees).
  find "${root}" \( \( "${prune[@]}" \) -o \( -type d -name '.*' ! -path "${root}" \) \) -prune \
    -o -type f -name "$1" -print
}

# pubspec.yaml: top-level dependencies (Flutter)
while IFS= read -r f; do
  awk -v file="${f}" '
    /^dependencies:/ {in_deps=1; next}
    /^[^ #]/ {in_deps=0}
    in_deps && /^  [A-Za-z0-9_]+:/ {sub(/:.*/, "", $1); print file ": " $1}
  ' "${f}"
done < <(find_manifests pubspec.yaml)

# package.json: dependencies (Expo / Node backends / admin)
while IFS= read -r f; do
  python3 -I - "${f}" <<'PY'
import json, sys
path = sys.argv[1]
try:
    data = json.load(open(path, encoding="utf-8"))
except (OSError, ValueError) as exc:
    print(f"{path}: could not parse ({exc})", file=sys.stderr)
    sys.exit(0)
for name in sorted((data.get("dependencies") or {}).keys()):
    print(f"{path}: {name}")
PY
done < <(find_manifests package.json)

# Podfile.lock: top-level pods (iOS)
while IFS= read -r f; do
  awk -v file="${f}" '
    /^PODS:/ {in_pods=1; next}
    /^[A-Z]/ {in_pods=0}
    in_pods && /^  - / {line=$0; sub(/^  - "?/, "", line); sub(/ .*/, "", line); print file ": " line}
  ' "${f}"
done < <(find_manifests Podfile.lock)

# Package.resolved: Swift packages
while IFS= read -r f; do
  grep -oE '"identity"[[:space:]]*:[[:space:]]*"[^"]+"' "${f}" \
    | sed -E 's/.*"([^"]+)"$/\1/' | sed "s|^|${f}: |" || true
done < <(find_manifests Package.resolved)

# Gradle: implementation/api coordinates (Android)
for name in build.gradle build.gradle.kts libs.versions.toml; do
  while IFS= read -r f; do
    grep -oE '"[a-zA-Z0-9_.-]+:[a-zA-Z0-9_.-]+(:[^"]*)?"|module *= *"[^"]+"' "${f}" \
      | tr -d '"' | sed -E 's/module *= *//' | sed "s|^|${f}: |" || true
  done < <(find_manifests "${name}")
done

# Python backends
while IFS= read -r f; do
  grep -vE '^\s*(#|$)' "${f}" | sed -E 's/[<>=!~;[ ].*//' | sed "s|^|${f}: |" || true
done < <(find_manifests requirements.txt)
