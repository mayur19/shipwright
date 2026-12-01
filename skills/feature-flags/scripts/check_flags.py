#!/usr/bin/env python3
"""Check the flag registry (docs/flags.md) for hygiene problems.

Fails (exit 1) when a flag has no owner, has an invalid removal value, is a
temporary flag past its removal date, or is a kill switch that isn't permanent.
Warns about temporary flags whose removal date is within --warn-days.

Usage: python3 scripts/check_flags.py [docs/flags.md] [--today YYYY-MM-DD] [--warn-days N]
Stdlib only.
"""

from __future__ import annotations

import argparse
import datetime as dt
import sys
from pathlib import Path

REQUIRED_COLUMNS = ("key", "type", "default", "owner", "removal", "kill_switch")


def parse_registry(text: str) -> list[dict[str, str]]:
    """Return rows of the first markdown table whose first header cell is 'key'."""
    rows: list[dict[str, str]] = []
    header: list[str] | None = None
    for line in text.splitlines():
        stripped = line.strip()
        if not stripped.startswith("|"):
            if header is not None and rows:
                break
            continue
        cells = [c.strip().strip("`") for c in stripped.strip("|").split("|")]
        if header is None:
            if cells and cells[0].lower() == "key":
                header = [c.lower() for c in cells]
            continue
        if all(set(c) <= set("-: ") for c in cells):
            continue
        rows.append(dict(zip(header, cells)))
    if header is None:
        raise ValueError("no table with a 'key' column found")
    missing = [c for c in REQUIRED_COLUMNS if c not in header]
    if missing:
        raise ValueError(f"registry table is missing columns: {', '.join(missing)}")
    return rows


def check_rows(rows: list[dict[str, str]], today: dt.date, warn_days: int):
    errors: list[str] = []
    warnings: list[str] = []
    for row in rows:
        key = row.get("key", "")
        if not key or key.startswith("<"):
            continue  # template placeholder row
        owner = row.get("owner", "")
        removal = row.get("removal", "").lower()
        kill_switch = row.get("kill_switch", "").lower() == "yes"
        if not owner or owner.startswith("<"):
            errors.append(f"{key}: no owner")
        if removal == "permanent":
            continue
        if kill_switch:
            errors.append(f"{key}: kill switches must be 'permanent'")
        try:
            due = dt.date.fromisoformat(removal)
        except ValueError:
            errors.append(f"{key}: removal '{removal}' is not YYYY-MM-DD or 'permanent'")
            continue
        if due < today:
            errors.append(f"{key}: removal date {due} has passed; remove the flag or extend it with a reason")
        elif (due - today).days <= warn_days:
            warnings.append(f"{key}: removal due {due}")
    return errors, warnings


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("path", nargs="?", default="docs/flags.md")
    parser.add_argument("--today", type=dt.date.fromisoformat, default=dt.date.today())
    parser.add_argument("--warn-days", type=int, default=14)
    args = parser.parse_args(argv)

    path = Path(args.path)
    if not path.is_file():
        print(f"ERROR {path}: not found")
        return 1
    try:
        rows = parse_registry(path.read_text(encoding="utf-8"))
    except ValueError as exc:
        print(f"ERROR {path}: {exc}")
        return 1

    errors, warnings = check_rows(rows, args.today, args.warn_days)
    for warning in warnings:
        print(f"WARN  {warning}")
    for error in errors:
        print(f"ERROR {error}")
    if errors:
        print(f"\n{len(errors)} flag problem(s) in {path}.")
        return 1
    print(f"OK: {len(rows)} flag row(s) checked in {path}.")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
