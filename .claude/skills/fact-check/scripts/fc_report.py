#!/usr/bin/env python3
"""Merge and report helper for the fact-check skill.

    fc_report.py merge  <run_dir> <group>     # G<n>-{general,structure,detail}.json -> G<n>-flags.json
    fc_report.py status <run_dir>             # which groups are done / missing what (for resume)
    fc_report.py report <run_dir> --section <path> [--key DOCS-XXXX] [--sources "server @ sha; ..."]
                                              # all G<n>-skeptic.json -> ../../report.md

Run with `python3 -I` (the run directory lives in Google Drive or similar; never import from it).
"""

import argparse
import datetime
import glob
import json
import os
import re
import sys

LENSES = ("general", "structure", "detail")


def load(path):
    with open(path) as fh:
        return json.load(fh)


def groups(run_dir):
    out = {}
    with open(os.path.join(run_dir, "groups.txt")) as fh:
        for line in fh:
            if ":" in line:
                g, pages = line.split(":", 1)
                out[g.strip()] = pages.split()
    return out


def cmd_merge(run_dir, group):
    flags = []
    for lens in LENSES:
        data = load(os.path.join(run_dir, "%s-%s.json" % (group, lens)))
        for page in data.get("pages", []):
            for d in page.get("discrepancies", []):
                d["page"] = page["page"]
                d["lens"] = lens
                flags.append(d)
    with open(os.path.join(run_dir, "%s-flags.json" % group), "w") as fh:
        json.dump(flags, fh, indent=1)
    print("%s: %d flags" % (group, len(flags)))


def cmd_status(run_dir):
    todo = 0
    for g in groups(run_dir):
        missing = [l for l in LENSES if not os.path.exists(os.path.join(run_dir, "%s-%s.json" % (g, l)))]
        skeptic = os.path.exists(os.path.join(run_dir, "%s-skeptic.json" % g))
        if skeptic:
            continue
        todo += 1
        print("%s: %s" % (g, "lenses missing: " + ", ".join(missing) if missing else "needs double-check"))
    print("all groups done" if not todo else "%d group(s) to run" % todo)


def short(page, section):
    return page[len(section):].lstrip("/") if page.startswith(section) else page


def cell(text):
    return str(text or "").replace("|", "\\|").replace("\n", " ").strip()


def cmd_report(run_dir, section, key, sources):
    gs = groups(run_dir)
    found, claims = [], {}
    for g, pages in gs.items():
        sk = os.path.join(run_dir, "%s-skeptic.json" % g)
        if not os.path.exists(sk):
            sys.exit("%s has no double-check yet (run `status`)" % g)
        found += load(sk)
        for lens in LENSES:
            for p in load(os.path.join(run_dir, "%s-%s.json" % (g, lens))).get("pages", []):
                claims[p["page"]] = max(claims.get(p["page"], 0), p.get("claims_checked", 0))
        for p in pages:
            claims.setdefault(p, 0)

    by = {v: [f for f in found if f.get("verdict") == v] for v in ("CONFIRMED", "OMISSION", "REJECTED")}
    conf_per_page = {}
    for f in by["CONFIRMED"]:
        conf_per_page[f["page"]] = conf_per_page.get(f["page"], 0) + 1
    date = re.sub(r"^fc-", "", os.path.basename(os.path.normpath(run_dir)))
    title_key = key or "no ticket"

    lines = [
        "# Fact-check report — %s (%s)" % (title_key, section), "",
        "| Field | Value |", "|-------|-------|",
        "| DOCS ticket | %s |" % (key or "—"),
        "| Section | %s (%d pages, %d groups) |" % (section, len(claims), len(gs)),
        "| Source | %s |" % (sources or "see target.md"),
        "| Generated | %s by fact-check |" % (date or datetime.date.today().isoformat()),
        "| Status | checked |",
        "| Result | %d confirmed · %d omissions · %d rejected · %d claims checked |" % (
            len(by["CONFIRMED"]), len(by["OMISSION"]), len(by["REJECTED"]), sum(claims.values())),
        "",
    ]
    for title, verdict in (("Confirmed errors", "CONFIRMED"), ("Omissions", "OMISSION")):
        lines += ["## %s" % title, ""]
        if not by[verdict]:
            lines += ["None.", ""]
            continue
        lines += ["| # | Page | Doc text | Problem | Source evidence | Lenses |",
                  "|---|------|----------|---------|-----------------|--------|"]
        for i, f in enumerate(by[verdict], 1):
            lines.append("| %d | %s | %s | %s | %s | %s |" % (
                i, cell(short(f["page"], section)), cell(f.get("quote")),
                cell(f.get("summary")), cell(f.get("evidence")), cell(", ".join(f.get("lenses", [])))))
        lines.append("")
    lines += ["## Rejected flags", ""]
    if by["REJECTED"]:
        lines += ["| Page | Flag | Why rejected |", "|------|------|--------------|"]
        for f in by["REJECTED"]:
            lines.append("| %s | %s | %s |" % (cell(short(f["page"], section)), cell(f.get("summary")), cell(f.get("reason"))))
    else:
        lines.append("None.")
    lines += ["", "## Pages checked", "", "| Page | Claims checked | Confirmed |", "|------|----------------|-----------|"]
    for p in sorted(claims):
        lines.append("| %s | %d | %d |" % (cell(short(p, section)), claims[p], conf_per_page.get(p, 0)))
    report = os.path.join(os.path.dirname(os.path.dirname(os.path.normpath(run_dir))), "report.md")
    with open(report, "w") as fh:
        fh.write("\n".join(lines) + "\n")
    print(report)
    print("%d confirmed, %d omissions, %d rejected" % (len(by["CONFIRMED"]), len(by["OMISSION"]), len(by["REJECTED"])))


def main():
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd", required=True)
    m = sub.add_parser("merge"); m.add_argument("run_dir"); m.add_argument("group")
    s = sub.add_parser("status"); s.add_argument("run_dir")
    r = sub.add_parser("report"); r.add_argument("run_dir"); r.add_argument("--section", required=True)
    r.add_argument("--key"); r.add_argument("--sources")
    a = ap.parse_args()
    if a.cmd == "merge":
        cmd_merge(a.run_dir, a.group)
    elif a.cmd == "status":
        cmd_status(a.run_dir)
    else:
        cmd_report(a.run_dir, a.section.rstrip("/"), a.key, a.sources)


if __name__ == "__main__":
    main()
