#!/usr/bin/env python3
"""cvecheck.py -- are the CVE lists consistent across the pages that carry them? (DOCS-6165)

A CVE fixed in a release is listed in two places: the release notes page of
that release, and the summary page for the product
(server/security/cve/community-server.md and enterprise-server.md). This
script reads both and reports every disagreement, in both directions:

  release notes -> summary   a release notes page names a CVE the summary does
                             not list for that version (or lists at all)
  summary -> release notes   the summary says a version fixed a CVE, and that
                             version's release notes page does not mention it

It reads files only, makes no network calls, and changes nothing.

Commands:
    cvecheck.py [check]         every gap in the working tree (the standing
                                inventory). Exit 1 if there is any.
    cvecheck.py new <rev>       only the gaps in the working tree that were not
                                there at <rev>. This is what CI runs: a PR is
                                gated on what it adds, not on history. Exit 1 if
                                there is any. Exit 2 if <rev> cannot be read,
                                because a gate that cannot run must not pass.
    cvecheck.py retro [--since YYYY-MM-DD]
                                the other direction of the problem: CVEs that
                                the summary lists against a release that
                                shipped BEFORE the CVE was published (so the
                                entry was necessarily added retroactively).
                                Informational, always exit 0. Roughly half of
                                all pairs are retroactive, so use --since to
                                look at recent releases.

Options for every command: --root DIR (another checkout; default the current
directory).

Scope and limits:
  * Release notes pages are the version pages only (12.3.4.md, 12.3.4-2.md),
    in any folder below the product's release-notes directory (so
    old-releases is covered), not what's-new pages, changelogs or READMEs.
  * A CVE is "mentioned" when its id appears anywhere on the page, so a prose
    mention counts as well as a table row.
  * Summary links to non-server products (for example "Connector/C 3.4.10")
    are ignored; only links whose text is a bare version number count.
  * The two sides can legitimately differ for a CVE added retroactively to a
    release that shipped earlier. The script reports the difference, it does
    not decide which side is right.
"""
import argparse
import pathlib
import re
import subprocess
import sys

CVE = re.compile(r"CVE-\d{4}-\d{4,7}")
ROW = re.compile(r"^\|\s*\[(CVE-\d{4}-\d{4,7})\]")
VERSION_LINK = re.compile(r"\[([0-9][0-9A-Za-z.\-]*)\]\(")
VERSION_DATE = re.compile(r"\[([0-9][0-9A-Za-z.\-]*)\]\([^)]*\)\s*\((\d{4}-\d{2}-\d{2})\)")
DATE = re.compile(r"\d{4}-\d{2}-\d{2}")
VERSION_PAGE = re.compile(r"\d+\.\d+\.\d+(-\d+)?")

PRODUCTS = {
    "Community Server": (
        "server/security/cve/community-server.md",
        "release-notes/community-server",
    ),
    "Enterprise Server": (
        "server/security/cve/enterprise-server.md",
        "release-notes/enterprise-server",
    ),
}


class SourceError(Exception):
    pass


class TreeSource:
    """Files as they are in the working tree."""

    label = "the working tree"

    def __init__(self, root):
        self.root = root

    def read(self, rel_path):
        try:
            return (self.root / rel_path).read_text(encoding="utf-8")
        except FileNotFoundError:
            raise SourceError(f"{rel_path} does not exist in {self.label}")

    def markdown_under(self, rel_dir):
        return sorted(
            str(p.relative_to(self.root)) for p in (self.root / rel_dir).rglob("*.md")
        )


class GitSource:
    """Files as they were at a git revision, read without touching the tree."""

    def __init__(self, root, rev):
        self.root = root
        self.label = f"revision {rev}"
        self.rev = rev
        probe = self._git("rev-parse", "--verify", "--quiet", f"{rev}^{{commit}}")
        if probe.returncode != 0:
            raise SourceError(
                f"cannot read revision {rev} -- no baseline (is this a shallow clone?)"
            )
        self.commit = probe.stdout.decode().strip()

    def _git(self, *args):
        return subprocess.run(
            ["git", "-C", str(self.root), *args],
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
        )

    def read(self, rel_path):
        out = self._git("show", f"{self.commit}:{rel_path}")
        if out.returncode != 0:
            raise SourceError(f"{rel_path} does not exist in {self.label}")
        return out.stdout.decode("utf-8")

    def markdown_under(self, rel_dir):
        out = self._git("ls-tree", "-r", "--name-only", self.commit, "--", rel_dir)
        if out.returncode != 0:
            raise SourceError(f"cannot list {rel_dir} in {self.label}")
        return sorted(
            p for p in out.stdout.decode("utf-8").splitlines() if p.endswith(".md")
        )


def summary_rows(source, rel_path):
    """CVE id -> (published date or None, {version: release date or None})."""
    rows = {}
    for line in source.read(rel_path).splitlines():
        row = ROW.match(line)
        if not row:
            continue
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        published = DATE.search(cells[1]) if len(cells) > 1 else None
        releases = {}
        for cell in cells:
            if "](" in cell and "cve.org" not in cell and "cve.mitre.org" not in cell:
                for version in VERSION_LINK.findall(cell):
                    releases.setdefault(version, None)
                for version, date in VERSION_DATE.findall(cell):
                    releases[version] = date
        rows[row.group(1)] = (published.group(0) if published else None, releases)
    return rows


def notes_pages(source, rel_dir):
    """version -> set of CVE ids on that version's release notes page.

    Also returns every version page, so a page with no CVE can be told apart
    from a version that has no page.
    """
    with_cves = {}
    all_versions = set()
    for path in source.markdown_under(rel_dir):
        stem = pathlib.PurePosixPath(path).stem
        if not VERSION_PAGE.fullmatch(stem):
            continue
        all_versions.add(stem)
        cves = set(CVE.findall(source.read(path)))
        if cves:
            with_cves[stem] = cves
    return with_cves, all_versions


def find_gaps(source):
    """Every gap in a source, as a set of (product, direction, version, cve, why)."""
    gaps = set()
    for product, (summary_path, notes_dir) in PRODUCTS.items():
        summary = summary_rows(source, summary_path)
        notes, all_versions = notes_pages(source, notes_dir)

        for version, cves in notes.items():
            for cve in cves:
                if cve not in summary:
                    gaps.add((product, "notes->summary", version, cve,
                              "not in the summary at all"))
                elif version not in summary[cve][1]:
                    gaps.add((product, "notes->summary", version, cve,
                              "in the summary, but not for this version"))

        for cve, (_, releases) in summary.items():
            for version in releases:
                if version in notes:
                    if cve not in notes[version]:
                        gaps.add((product, "summary->notes", version, cve,
                                  "page does not mention it"))
                elif version in all_versions:
                    gaps.add((product, "summary->notes", version, cve,
                              "page mentions no CVE at all"))
    return gaps


def print_gaps(gaps, heading):
    print(heading)
    if not gaps:
        print("  none")
        return
    for product in PRODUCTS:
        mine = sorted(g for g in gaps if g[0] == product)
        if not mine:
            continue
        print(f"  {product}")
        for direction in ("notes->summary", "summary->notes"):
            part = [g for g in mine if g[1] == direction]
            if not part:
                continue
            label = ("release notes name a CVE the summary does not list"
                     if direction == "notes->summary"
                     else "summary lists a CVE the release notes do not mention")
            print(f"    {label}: {len(part)}")
            for _, _, version, cve, why in part:
                print(f"      {version}: {cve} ({why})")


def command_check(root, _args):
    gaps = find_gaps(TreeSource(root))
    print_gaps(gaps, f"CVE consistency: {len(gaps)} gap(s) in the working tree")
    return 1 if gaps else 0


def command_new(root, args):
    base = GitSource(root, args.rev)
    head = find_gaps(TreeSource(root))
    before = find_gaps(base)
    added = head - before
    fixed = before - head
    print_gaps(added, f"CVE consistency: {len(added)} gap(s) not present at {args.rev}")
    print(f"({len(head)} gap(s) in total now, {len(fixed)} closed since {args.rev}.)")
    if added:
        print()
        print("Each line is a CVE the release notes and the summary page disagree on.")
        print("Fix whichever side is wrong; see .claude/hooks/cvecheck.py for what is compared.")
    return 1 if added else 0


def command_retro(root, args):
    source = TreeSource(root)
    since = args.since
    total = 0
    for product, (summary_path, _) in PRODUCTS.items():
        pairs = []
        for cve, (published, releases) in summary_rows(source, summary_path).items():
            if not published:
                continue
            for version, released in releases.items():
                if released and published > released and (not since or released >= since):
                    pairs.append((released, version, cve, published))
        pairs.sort()
        total += len(pairs)
        window = f" released on or after {since}" if since else ""
        print(f"{product}: {len(pairs)} CVE/version pair(s){window} where the CVE was "
              "published after the release")
        for released, version, cve, published in pairs:
            print(f"  {version} ({released}): {cve} published {published}")
    return 0


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--root", default=".", help="repository root (default: current directory)")
    sub = parser.add_subparsers(dest="command")
    sub.add_parser("check", help="every gap in the working tree (default)")
    new = sub.add_parser("new", help="only gaps not present at a base revision")
    new.add_argument("rev", help="the base revision to compare against")
    retro = sub.add_parser("retro", help="CVEs listed against releases that predate their publication")
    retro.add_argument("--since", help="only releases on or after this date (YYYY-MM-DD)")
    args = parser.parse_args()

    root = pathlib.Path(args.root).resolve()
    handler = {"new": command_new, "retro": command_retro}.get(args.command, command_check)
    try:
        return handler(root, args)
    except SourceError as err:
        print(f"cvecheck: {err}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main())
