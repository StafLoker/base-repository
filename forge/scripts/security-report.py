#!/usr/bin/env python3
"""Write the pull request body of the weekly security update, from two osv-scanner reports.

Usage: security-report.py BEFORE_JSON AFTER_JSON BODY_FILE [--changelog CHANGELOG.md]
                          [--whats-new WHATS_NEW.md --whats-new-text SENTENCE]

BEFORE_JSON is the audit before the update. AFTER_JSON is the one after it, made with `--all-packages`
so it lists every installed package and the new version of each can be read. Both are
`osv-scanner --format json`. One row per installed package. An advisory still in AFTER_JSON was not
fixed. With --changelog, each package whose version changed is added under `### Security` of the
`## [Unreleased]` section. With --whats-new, when the file exists and something was fixed, SENTENCE (one line
for the people who use the software, in their language) is added once under `## [Unreleased]` of that file. Prints `fixed=N` and `unfixed=N` (packages), and appends them to
$GITHUB_OUTPUT when it is set.
"""

import argparse
import json
import os
from dataclasses import dataclass
from pathlib import Path

ADVISORY_URL = "https://osv.dev/vulnerability/"
RATINGS = [(9.0, "Critical"), (7.0, "High"), (4.0, "Medium"), (0.1, "Low")]
UNKNOWN = "Unknown"
UNRELEASED = "## [Unreleased]"
SECURITY = "### Security"


@dataclass(frozen=True)
class Advisory:
    id: str
    aliases: frozenset[str]
    score: float
    fixed_in: tuple[str, ...]


@dataclass(frozen=True)
class Installed:
    source: str
    ecosystem: str
    name: str
    version: str
    advisories: tuple[Advisory, ...]


@dataclass(frozen=True)
class Row:
    name: str
    ecosystem: str
    version: str
    new_version: str
    advisories: tuple[Advisory, ...]

    @property
    def score(self) -> float:
        return max(a.score for a in self.advisories)

    @property
    def severity(self) -> str:
        return next((name for floor, name in RATINGS if self.score >= floor), UNKNOWN)


def fixed_versions(vulnerabilities: list[dict]) -> tuple[str, ...]:
    return tuple(
        sorted(
            {
                event["fixed"]
                for v in vulnerabilities
                for affected in v.get("affected", [])
                for r in affected.get("ranges", [])
                if r.get("type") in ("ECOSYSTEM", "SEMVER")
                for event in r.get("events", [])
                if "fixed" in event
            }
        )
    )


def advisories_of(package: dict) -> tuple[Advisory, ...]:
    by_id = {v["id"]: v for v in package.get("vulnerabilities", [])}
    advisories = []

    for group in package.get("groups", []):
        ids = group["ids"]
        advisories.append(
            Advisory(
                id=next((i for i in ids if i.startswith("GHSA")), ids[0]),
                aliases=frozenset(ids),
                score=float(group.get("max_severity") or 0),
                fixed_in=fixed_versions([by_id[i] for i in ids if i in by_id]),
            )
        )

    return tuple(advisories)


def installed_of(report: dict) -> list[Installed]:
    return [
        Installed(
            source=result["source"]["path"],
            ecosystem=package["package"]["ecosystem"],
            name=package["package"]["name"],
            version=package["package"]["version"],
            advisories=advisories_of(package),
        )
        for result in report.get("results", [])
        for package in result.get("packages", [])
    ]


def rows_of(before: list[Installed], after: list[Installed]) -> tuple[list[Row], list[Row]]:
    fixed, unfixed = [], []

    for package in (p for p in before if p.advisories):
        same = [a for a in after if (a.source, a.ecosystem, a.name) == (package.source, package.ecosystem, package.name)]
        new_version = ", ".join(sorted({a.version for a in same})) or "removed"
        still = {alias for a in same for adv in a.advisories for alias in adv.aliases}
        left = tuple(a for a in package.advisories if a.aliases & still)
        gone = tuple(a for a in package.advisories if not a.aliases & still)

        if gone:
            fixed.append(Row(package.name, package.ecosystem, package.version, new_version, gone))

        if left:
            unfixed.append(Row(package.name, package.ecosystem, new_version, new_version, left))

    return (
        sorted(fixed, key=lambda r: (-r.score, r.name)),
        sorted(unfixed, key=lambda r: (-r.score, r.name)),
    )


def advisory_cell(advisories: tuple[Advisory, ...]) -> str:
    return ", ".join(f"[{a.id}]({ADVISORY_URL}{a.id})" for a in sorted(advisories, key=lambda a: -a.score))


# A project with one ecosystem does not need an Ecosystem column. In a monorepo with several (npm and PyPI,
# say), add it after Dependency in both tables with `r.ecosystem`: the same name can be two packages.
def fixed_table(rows: list[Row]) -> str:
    lines = [
        f"| `{r.name}` | {r.severity} | {r.version} | {r.new_version} | {advisory_cell(r.advisories)} |"
        for r in rows
    ]
    return (
        "| Dependency | Severity | Previous version | New version | Advisories |\n"
        "| --- | --- | --- | --- | --- |\n" + "\n".join(lines)
    )


def unfixed_table(rows: list[Row]) -> str:
    lines = [
        f"| `{r.name}` | {r.severity} | {r.version} | {advisory_cell(r.advisories)} "
        f"| {', '.join(sorted({v for a in r.advisories for v in a.fixed_in})) or 'no fixed version'} |"
        for r in rows
    ]
    return (
        "| Dependency | Severity | Installed version | Advisories | Fixed in |\n"
        "| --- | --- | --- | --- | --- |\n" + "\n".join(lines)
    )


def body(fixed: list[Row], unfixed: list[Row]) -> str:
    text = (
        "Dependencies with a known vulnerability, updated by the weekly security run.\n\n"
        if fixed
        else "No vulnerability was fixed by the weekly security run.\n\n"
    )

    if fixed:
        text += f"{fixed_table(fixed)}\n\nThe checks of the CI passed on this change before the pull request was opened.\n"

    if unfixed:
        text += (
            "\n### Not fixed\n\n"
            "No update inside the version ranges of the project removes these advisories. "
            "The run is red until they are handled.\n\n"
            f"{unfixed_table(unfixed)}\n"
        )

    return text


def add_to_changelog(path: Path, fixed: list[Row]) -> None:
    lines = path.read_text().split("\n")
    entries = [f"- `{r.name}` {r.version} → {r.new_version}" for r in fixed if r.version != r.new_version]
    start = lines.index(UNRELEASED) if UNRELEASED in lines else -1

    if start >= 0 and entries:
        end = next((i for i in range(start + 1, len(lines)) if lines[i].startswith("## ")), len(lines))
        section = next((i for i in range(start + 1, end) if lines[i] == SECURITY), -1)

        if section >= 0:
            lines[section + 1 : section + 1] = ["", *entries]
        else:
            lines[start + 1 : start + 1] = ["", SECURITY, "", *entries]

        path.write_text("\n".join(lines))


def add_to_whats_new(path: Path, sentence: str) -> None:
    lines = path.read_text().split("\n")
    entry = f"- {sentence}"
    start = lines.index(UNRELEASED) if UNRELEASED in lines else -1
    end = next((i for i in range(start + 1, len(lines)) if lines[i].startswith("## ")), len(lines)) if start >= 0 else -1

    if start < 0:
        first = next((i for i, line in enumerate(lines) if line.startswith("## ")), len(lines))
        lines[first:first] = [UNRELEASED, "", entry, ""]
        path.write_text("\n".join(lines))
    elif entry not in lines[start:end]:
        lines[start + 1 : start + 1] = ["", entry]
        path.write_text("\n".join(lines))


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("before")
    parser.add_argument("after")
    parser.add_argument("body")
    parser.add_argument("--changelog")
    parser.add_argument("--whats-new")
    parser.add_argument("--whats-new-text")
    args = parser.parse_args()

    if args.whats_new and not args.whats_new_text:
        parser.error("--whats-new needs --whats-new-text")

    before = installed_of(json.loads(Path(args.before).read_text()))
    after = installed_of(json.loads(Path(args.after).read_text()))
    fixed, unfixed = rows_of(before, after)

    Path(args.body).write_text(body(fixed, unfixed))

    if args.changelog and Path(args.changelog).exists():
        add_to_changelog(Path(args.changelog), fixed)

    if args.whats_new and fixed and Path(args.whats_new).exists():
        add_to_whats_new(Path(args.whats_new), args.whats_new_text)

    counts = f"fixed={len(fixed)}\nunfixed={len(unfixed)}\n"
    print(counts, end="")

    if "GITHUB_OUTPUT" in os.environ:
        with open(os.environ["GITHUB_OUTPUT"], "a") as out:
            out.write(counts)


if __name__ == "__main__":
    main()
