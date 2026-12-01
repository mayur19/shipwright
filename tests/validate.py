#!/usr/bin/env python3
"""Portable-skill linter for Shipwright.

Enforces the Agent Skills spec (agentskills.io) plus the stricter subset that
loads unchanged in Claude Code, Codex and Antigravity:

* name: 1-64 chars, [a-z0-9-], no leading/trailing/double hyphen, == dir name
* description: required, 1-1024 chars
* frontmatter keys limited to the portable six
* SKILL.md body <= 500 lines
* relative links inside a skill must resolve
* no vendor-specific tool names in skill text (keeps skills tool-agnostic)

Also checks that the Claude and Codex plugin manifests agree with each other.

Usage: python3 tests/validate.py [repo_root]   (exit 1 on any error)
Stdlib only, so contributors need nothing installed.
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

PORTABLE_KEYS = {
    "name", "description", "license", "compatibility", "metadata", "allowed-tools",
}
NAME_RE = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")
MAX_NAME = 64
MAX_DESCRIPTION = 1024
MAX_COMPATIBILITY = 500
MAX_BODY_LINES = 500
LINK_RE = re.compile(r"\]\(([^)#\s]+)(?:#[^)]*)?\)")
# Tool names that exist in only one agent. Skills must describe the action
# ("ask the user", "search the web") so every agent can map it to its own tool.
VENDOR_TOOL_NAMES = (
    "AskUserQuestion", "WebSearch", "WebFetch", "TodoWrite", "ExitPlanMode",
    "NotebookEdit", "SlashCommand", "TaskCreate",
)


def parse_frontmatter(text: str) -> tuple[dict | None, str, str | None]:
    """Return (frontmatter, body, error). Supports flat keys plus one nested map."""
    if not text.startswith("---\n"):
        return None, text, "SKILL.md must start with YAML frontmatter ('---')"
    end = text.find("\n---", 4)
    if end == -1:
        return None, text, "frontmatter is not closed with '---'"
    raw = text[4:end]
    body = text[end + 4:].lstrip("\n")
    data: dict = {}
    current_map: str | None = None
    for lineno, line in enumerate(raw.splitlines(), start=2):
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        if line.startswith((" ", "\t")):
            if current_map is None:
                return None, body, f"frontmatter line {lineno}: unexpected indent"
            key, sep, value = line.strip().partition(":")
            if not sep:
                return None, body, f"frontmatter line {lineno}: expected 'key: value'"
            data[current_map][key.strip()] = _unquote(value.strip())
            continue
        key, sep, value = line.partition(":")
        if not sep:
            return None, body, f"frontmatter line {lineno}: expected 'key: value'"
        key, value = key.strip(), value.strip()
        if value == "":
            data[key] = {}
            current_map = key
        else:
            data[key] = _unquote(value)
            current_map = None
    return data, body, None


def _unquote(value: str) -> str:
    if len(value) >= 2 and value[0] == value[-1] and value[0] in "\"'":
        return value[1:-1]
    return value


def check_name(name: str) -> list[str]:
    errors = []
    if not name:
        return ["name is empty"]
    if len(name) > MAX_NAME:
        errors.append(f"name '{name}' exceeds {MAX_NAME} chars")
    if not NAME_RE.match(name):
        errors.append(
            f"name '{name}' must be lowercase a-z, 0-9 and single hyphens, "
            "with no leading/trailing hyphen"
        )
    return errors


def validate_skill(skill_dir: Path) -> list[str]:
    label = f"skills/{skill_dir.name}"
    skill_md = skill_dir / "SKILL.md"
    if not skill_md.is_file():
        return [f"{label}: missing SKILL.md"]
    text = skill_md.read_text(encoding="utf-8")
    fm, body, err = parse_frontmatter(text)
    if err:
        return [f"{label}: {err}"]

    errors = []
    extra = sorted(set(fm) - PORTABLE_KEYS)
    if extra:
        errors.append(
            f"{label}: non-portable frontmatter keys {extra}; "
            f"allowed: {sorted(PORTABLE_KEYS)}"
        )

    name = fm.get("name", "")
    errors += [f"{label}: {e}" for e in check_name(name if isinstance(name, str) else "")]
    if name != skill_dir.name:
        errors.append(f"{label}: name '{name}' must match directory '{skill_dir.name}'")

    desc = fm.get("description")
    if not isinstance(desc, str) or not desc.strip():
        errors.append(f"{label}: description is required")
    elif len(desc) > MAX_DESCRIPTION:
        errors.append(f"{label}: description is {len(desc)} chars (max {MAX_DESCRIPTION})")

    compat = fm.get("compatibility")
    if isinstance(compat, str) and len(compat) > MAX_COMPATIBILITY:
        errors.append(f"{label}: compatibility exceeds {MAX_COMPATIBILITY} chars")

    if body.count("\n") > MAX_BODY_LINES:
        errors.append(f"{label}: SKILL.md body exceeds {MAX_BODY_LINES} lines; "
                      "move detail into references/")

    errors += _check_links(skill_dir, label)
    errors += _check_vendor_tools(skill_dir, label)
    return errors


def _skill_text_files(skill_dir: Path):
    for path in sorted(skill_dir.rglob("*.md")):
        yield path


def _check_links(skill_dir: Path, label: str) -> list[str]:
    errors = []
    for path in _skill_text_files(skill_dir):
        for target in LINK_RE.findall(path.read_text(encoding="utf-8")):
            if "://" in target or target.startswith(("mailto:", "/")):
                continue
            rel = path.relative_to(skill_dir)
            resolved = (path.parent / target).resolve()
            if not resolved.is_relative_to(skill_dir.resolve()):
                errors.append(
                    f"{label}/{rel}: link '{target}' points outside the skill; "
                    "skills install one folder at a time, so name the other "
                    "skill in plain text instead"
                )
            elif not resolved.exists():
                errors.append(f"{label}/{rel}: broken link '{target}'")
    return errors


def _check_vendor_tools(skill_dir: Path, label: str) -> list[str]:
    errors = []
    for path in _skill_text_files(skill_dir):
        text = path.read_text(encoding="utf-8")
        for tool in VENDOR_TOOL_NAMES:
            if re.search(rf"\b{tool}\b", text):
                rel = path.relative_to(skill_dir)
                errors.append(
                    f"{label}/{rel}: tool-specific name '{tool}'; describe the "
                    "action instead (e.g. 'ask the user', 'search the web')"
                )
    return errors


def validate_skills(skills_root: Path) -> list[str]:
    if not skills_root.is_dir():
        return [f"{skills_root}: skills directory not found"]
    errors = []
    for skill_dir in sorted(p for p in skills_root.iterdir() if p.is_dir()):
        errors += validate_skill(skill_dir)
    return errors


def _load_json(root: Path, rel: str, errors: list[str]) -> dict | None:
    path = root / rel
    if not path.is_file():
        errors.append(f"{rel}: missing")
        return None
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        errors.append(f"{rel}: invalid JSON ({exc})")
        return None


def validate_manifests(root: Path) -> list[str]:
    errors: list[str] = []
    claude = _load_json(root, ".claude-plugin/plugin.json", errors)
    claude_market = _load_json(root, ".claude-plugin/marketplace.json", errors)
    portable = _load_json(root, "plugin.json", errors)
    codex_market = _load_json(root, ".agents/plugins/marketplace.json", errors)
    if errors:
        return errors

    name = claude.get("name")
    for rel, data in (("plugin.json", portable),):
        if data.get("name") != name:
            errors.append(f"{rel}: name '{data.get('name')}' does not match "
                          f".claude-plugin/plugin.json '{name}'")
        if data.get("version") != claude.get("version"):
            errors.append(f"{rel}: version '{data.get('version')}' differs from "
                          f".claude-plugin/plugin.json '{claude.get('version')}'")

    for rel, market in ((".claude-plugin/marketplace.json", claude_market),
                        (".agents/plugins/marketplace.json", codex_market)):
        plugins = market.get("plugins") or []
        if not plugins:
            errors.append(f"{rel}: plugins[] is empty")
        for entry in plugins:
            if entry.get("name") != name:
                errors.append(f"{rel}: plugin '{entry.get('name')}' does not match "
                              f"plugin name '{name}'")
            if not entry.get("source"):
                errors.append(f"{rel}: plugin '{entry.get('name')}' has no source")

    if not (claude_market.get("owner") or {}).get("name"):
        errors.append(".claude-plugin/marketplace.json: owner.name is required")
    for entry in codex_market.get("plugins") or []:
        for key in ("policy", "category"):
            if key not in entry:
                errors.append(f".agents/plugins/marketplace.json: plugin "
                              f"'{entry.get('name')}' missing '{key}'")
    return errors


def main(argv: list[str]) -> int:
    root = Path(argv[1]) if len(argv) > 1 else Path(__file__).resolve().parent.parent
    errors = validate_skills(root / "skills") + validate_manifests(root)
    for err in errors:
        print(f"ERROR {err}")
    count = len([p for p in (root / "skills").glob("*/SKILL.md")])
    if errors:
        print(f"\n{len(errors)} error(s) across {count} skill(s).")
        return 1
    print(f"OK: {count} skill(s) and 4 manifests valid.")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
