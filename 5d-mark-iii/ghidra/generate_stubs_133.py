#!/usr/bin/env python3
"""Generate a conservative 5D3.133 stubs draft from the verified ledger."""

import argparse
import csv
import re
from pathlib import Path


NSTUB_RE = re.compile(
    r"^(?P<indent>\s*)NSTUB\(\s*(?P<address>[^,]+),\s*(?P<name>[^)\s]+)\s*\)(?P<tail>.*)$"
)


def load_verified(path: Path) -> dict[str, str]:
    with path.open(newline="") as stream:
        return {row["symbol"]: row["address"] for row in csv.DictReader(stream)}


def load_status(path: Path) -> dict[str, dict[str, str]]:
    with path.open(newline="") as stream:
        return {row["name"]: row for row in csv.DictReader(stream)}


def render_line(line: str, verified: dict[str, str], status: dict[str, dict[str, str]]) -> str:
    match = NSTUB_RE.match(line)
    if not match:
        return line

    name = match.group("name")
    tail = match.group("tail")
    indent = match.group("indent")
    if name == "firmware_entry":
        return line
    if name in verified:
        return f"{indent}NSTUB({verified[name]}, {name}) /* verified 5D3.133 */{tail}"

    row = status.get(name)
    if row and row["migration_status"] == "same_ram_target_referenced":
        return f"{line} /* unchanged RAM target; referenced by 5D3.133 ROM */"

    old_address = match.group("address").strip()
    return (
        f"{indent}/* UNRESOLVED 5D3.133 (old 1.2.3 value {old_address}): "
        f"NSTUB({old_address}, {name}) */{tail}"
    )


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("old_stubs", type=Path)
    parser.add_argument("verified_csv", type=Path)
    parser.add_argument("status_csv", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()

    verified = load_verified(args.verified_csv)
    status = load_status(args.status_csv)
    source = args.old_stubs.read_text().replace(
        "Canon 1.2.3 firmware for the 5D Mark III",
        "Canon 1.3.3 firmware for the 5D Mark III",
    )
    rendered = [
        "/* ANALYSIS DRAFT ONLY: not approved for loading on a camera. */",
        "/* Generated from 5D3.123 with unverified declarations disabled. */",
        *[render_line(line, verified, status) for line in source.splitlines()],
        "",
    ]
    args.output.write_text("\n".join(rendered))


if __name__ == "__main__":
    main()
