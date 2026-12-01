#!/usr/bin/env bash
# Shipwright installer: copies the skills into the folders each agent scans.
#
#   ./install.sh --tool claude|codex|antigravity|all [--scope project|user]
#                [--project-dir DIR] [--only a,b,c] [--link] [--force]
#                [--uninstall] [--dry-run]
#
# Paths (from each tool's docs):
#   claude       project: .claude/skills         user: ~/.claude/skills
#   codex        project: .agents/skills         user: ~/.agents/skills
#   antigravity  project: .agents/skills         user: ~/.gemini/config/skills
#
# Plugin installs are the alternative (see README). Only Shipwright's own skill
# folders are ever written or removed; other skills are left alone.
set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/skills"
TOOL=""
SCOPE="project"
PROJECT_DIR="$PWD"
ONLY=""
MODE="copy"
FORCE=0
UNINSTALL=0
DRY_RUN=0

usage() { sed -n '2,15p' "$0" | sed 's/^# \{0,1\}//'; exit "${1:-0}"; }
die() { echo "error: $*" >&2; exit 1; }

while [[ $# -gt 0 ]]; do
  case "$1" in
    --tool) TOOL="${2:-}"; shift 2 ;;
    --scope) SCOPE="${2:-}"; shift 2 ;;
    --project-dir) PROJECT_DIR="${2:-}"; shift 2 ;;
    --only) ONLY="${2:-}"; shift 2 ;;
    --link) MODE="link"; shift ;;
    --force) FORCE=1; shift ;;
    --uninstall) UNINSTALL=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage 0 ;;
    *) echo "unknown option: $1" >&2; usage 1 ;;
  esac
done

[[ -n "$TOOL" ]] || { echo "error: --tool is required" >&2; usage 1; }
[[ "$SCOPE" == "project" || "$SCOPE" == "user" ]] || die "--scope must be project or user"
[[ -d "$SRC_DIR" ]] || die "skills/ not found next to install.sh"
if [[ "$SCOPE" == "project" ]]; then
  [[ -d "$PROJECT_DIR" ]] || die "project dir '$PROJECT_DIR' does not exist"
  PROJECT_DIR="$(cd "$PROJECT_DIR" && pwd)"
fi

target_for() {
  local tool="$1"
  case "$tool:$SCOPE" in
    claude:project) echo "$PROJECT_DIR/.claude/skills" ;;
    claude:user) echo "$HOME/.claude/skills" ;;
    codex:project|antigravity:project) echo "$PROJECT_DIR/.agents/skills" ;;
    codex:user) echo "$HOME/.agents/skills" ;;
    antigravity:user) echo "$HOME/.gemini/config/skills" ;;
    *) die "unknown tool '$tool' (use claude, codex, antigravity or all)" ;;
  esac
}

skill_names() {
  if [[ -n "$ONLY" ]]; then
    tr ',' '\n' <<<"$ONLY"
  else
    find "$SRC_DIR" -mindepth 1 -maxdepth 1 -type d -exec basename {} \; | sort
  fi
}

run() { if [[ $DRY_RUN -eq 1 ]]; then echo "  would: $*"; else "$@"; fi; }

install_into() {
  local dest="$1" name src
  run mkdir -p "$dest"
  while IFS= read -r name; do
    [[ -n "$name" ]] || continue
    src="$SRC_DIR/$name"
    [[ -f "$src/SKILL.md" ]] || die "no such skill: $name"
    if [[ -e "$dest/$name" || -L "$dest/$name" ]]; then
      if [[ $FORCE -eq 0 ]]; then
        echo "  skip $name (exists; use --force to replace)"; continue
      fi
      run rm -rf "${dest:?}/$name"
    fi
    if [[ "$MODE" == "link" ]]; then run ln -s "$src" "$dest/$name"
    else run cp -R "$src" "$dest/$name"; fi
    echo "  + $name"
  done < <(skill_names)
}

uninstall_from() {
  local dest="$1" name
  while IFS= read -r name; do
    [[ -n "$name" ]] || continue
    if [[ -e "$dest/$name" || -L "$dest/$name" ]]; then
      run rm -rf "${dest:?}/$name"; echo "  - $name"
    fi
  done < <(skill_names)
}

if [[ "$TOOL" == "all" ]]; then TOOLS=(claude codex antigravity); else TOOLS=("$TOOL"); fi

DONE_DIRS=""
for t in "${TOOLS[@]}"; do
  dest="$(target_for "$t")"
  # Codex and Antigravity share .agents/skills at project scope; do it once.
  if [[ "$DONE_DIRS" == *"|$dest|"* ]]; then continue; fi
  DONE_DIRS="$DONE_DIRS|$dest|"
  label="$t"
  [[ "$dest" == *"/.agents/skills" && "$SCOPE" == "project" ]] && label="codex + antigravity"
  echo "$label ($SCOPE) -> $dest"
  if [[ $UNINSTALL -eq 1 ]]; then uninstall_from "$dest"; else install_into "$dest"; fi
done

if [[ $UNINSTALL -eq 0 && $DRY_RUN -eq 0 ]]; then
  echo
  echo "Done. Restart your agent, then say: \"start shipwright\" (or run the 'start' skill)."
fi
