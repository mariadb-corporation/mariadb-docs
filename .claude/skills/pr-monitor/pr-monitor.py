#!/usr/bin/env python3
"""Open-PR report for mariadb-corporation/mariadb-docs, for the pr-monitor skill.

    pr-monitor.py --check                 # preflight: gh, sign-in, repo access, org membership
    pr-monitor.py [GROUP] [options]       # the report, as Markdown
    pr-monitor.py --json                  # the same data as JSON

GROUP is one of: docs-team, mdb, external, automation, mine (default: all groups).

Options:
    --days N       threshold between In flight and Stale (default 3)
    --calendar     count calendar days instead of working days (Mon-Fri)
    --label NAME   only PRs that carry this label
    --json         the same data as JSON (preflight failures too)

Each PR goes into one author group (first match wins):
    1. Automation      a bot login
    2. Docs team       a login in DOCS_TEAM below
    3. MDB developers  a login starting with "mariadb-", or a member of the
                       mariadb-corporation organization
    4. External        everyone else
and into one status bucket:
    Needs attention    no label
    In flight          labeled, updated within the last N days
    Stale              labeled, not updated for more than N days

READ-ONLY. The gh calls here run with the user's own GitHub token, outside
Claude Code's permission checks, so the script must never write. Every call
goes through run_gh(), which refuses anything but the reads listed in
check_read_only(); the tests assert that.

Python 3 standard library only.
"""

import argparse
import datetime
import json
import re
import shutil
import subprocess
import sys
import time

REPO = "mariadb-corporation/mariadb-docs"
ORG = "mariadb-corporation"
PR_LIMIT = 500
MIN_GH = (2, 4, 0)

# The docs team. Changing the team is a one-line PR; keep SKILL.md in step.
DOCS_TEAM = {
    "mariadb-IgorGusev",
    "mariadb-udaydubey",
    "mariadb-tauseefkhan",
    "dbart",
    "mariadb-stefan-hinz",
    "mariadb-DariaUsova",
}
MDB_PREFIX = "mariadb-"
BOT_LOGINS = {"github-actions", "dependabot"}

GROUPS = [
    ("automation", "Automation"),
    ("docs-team", "Docs team"),
    ("mdb", "MDB developers"),
    ("external", "External"),
]
BUCKETS = [
    ("attention", "Needs attention"),
    ("flight", "In flight"),
    ("stale", "Stale"),
]

PR_FIELDS = ",".join([
    "number", "title", "url", "author", "labels", "isDraft", "createdAt",
    "updatedAt", "baseRefName", "additions", "deletions", "changedFiles",
    "reviews", "reviewRequests", "mergeStateStatus", "statusCheckRollup",
])


class GhError(Exception):
    pass


# --------------------------------------------------------------------------
# gh access: read-only by construction
# --------------------------------------------------------------------------

# Any of these can turn `gh api` into a write, in either the "--flag value" or the
# "--flag=value" form. -H is refused too: the script never sends headers, and a header
# is one more way to change what a request does.
WRITE_FLAGS = ("-X", "--method", "-f", "--raw-field", "-F", "--field", "--input",
               "-H", "--header")


def check_read_only(args):
    """Raise ValueError unless `gh <args>` is one of the reads this script may make."""
    if args[:1] == ["--version"]:
        return
    if args[:2] in (["pr", "list"], ["pr", "view"]):
        return
    if args[:2] == ["auth", "status"]:
        return
    if args[:1] == ["api"]:
        if any(a == f or a.startswith(f + "=") or (len(f) == 2 and a.startswith(f))
               for a in args[1:] for f in WRITE_FLAGS):
            raise ValueError(f"write flag in gh call: {args}")
        paths = [a for a in args[1:] if not a.startswith("-")]
        # --jq takes a value that is not a path
        if "--jq" in args:
            jq = args[args.index("--jq") + 1]
            paths = [p for p in paths if p != jq]
        if len(paths) == 1 and (paths[0] == "user"
                                or paths[0] == "user/teams"
                                or paths[0].startswith("user/memberships/orgs/")
                                or paths[0].startswith("repos/")):
            return
    raise ValueError(f"gh call not allowed (read-only script): {args}")


def run_gh(args, check=True):
    check_read_only(args)
    try:
        proc = subprocess.run(["gh"] + args, capture_output=True, text=True)
    except FileNotFoundError:
        raise GhError("gh is not installed. Install the GitHub CLI: https://cli.github.com/")
    if check and proc.returncode != 0:
        raise GhError(f"gh {' '.join(args[:3])} failed: {proc.stderr.strip()}")
    return proc


# --------------------------------------------------------------------------
# Collection
# --------------------------------------------------------------------------

def fetch_prs(repo, gh=run_gh):
    out = gh(["pr", "list", "--repo", repo, "--state", "open", "--limit", str(PR_LIMIT),
              "--json", PR_FIELDS]).stdout
    return json.loads(out)


def fetch_rest(repo, gh=run_gh):
    """PR number -> (author_association, head SHA); gh pr list exposes neither."""
    out = gh(["api", "--paginate", f"repos/{repo}/pulls?state=open&per_page=100",
              "--jq", r'.[] | "\(.number)\t\(.author_association)\t\(.head.sha)"']).stdout
    rest = {}
    for line in out.splitlines():
        parts = line.split("\t")
        if len(parts) == 3:
            rest[int(parts[0])] = (parts[1].strip(), parts[2].strip())
    return rest


def awaiting_approval(repo, sha, gh=run_gh):
    """Workflow runs waiting for a maintainer to approve them (fork PRs, first-time
    contributors). They never reach statusCheckRollup, so UNSTABLE looks unexplained.
    Returns the count, or None when the lookup failed (rate limit, network)."""
    if not sha:
        return None
    proc = gh(["api", f"repos/{repo}/actions/runs?head_sha={sha}&status=action_required&per_page=1",
               "--jq", ".total_count"], check=False)
    if proc.returncode != 0:
        return None
    try:
        return int(proc.stdout.strip())
    except ValueError:
        return None


def requery_unknown(prs, repo, gh=run_gh, wait=5):
    """GitHub computes merge state lazily: ask once more for UNKNOWN ones."""
    unknown = [p for p in prs if p.get("mergeStateStatus") == "UNKNOWN"]
    if not unknown:
        return
    time.sleep(wait)
    for p in unknown:
        proc = gh(["pr", "view", str(p["number"]), "--repo", repo, "--json", "mergeStateStatus"],
                  check=False)
        if proc.returncode == 0:
            p["mergeStateStatus"] = json.loads(proc.stdout).get("mergeStateStatus", "UNKNOWN")


def current_login(gh=run_gh):
    return gh(["api", "user", "--jq", ".login"]).stdout.strip()


def my_teams(gh=run_gh):
    """Slugs of the signed-in user's teams in ORG, or None if they can't be read."""
    proc = gh(["api", "--paginate", "user/teams",
               "--jq", f'.[] | select(.organization.login == "{ORG}") | .slug'], check=False)
    if proc.returncode != 0:
        return None
    return {line.strip().lower() for line in proc.stdout.splitlines() if line.strip()}


def is_org_member(gh=run_gh):
    proc = gh(["api", f"user/memberships/orgs/{ORG}", "--jq", ".state"], check=False)
    return proc.returncode == 0 and proc.stdout.strip() == "active"


# --------------------------------------------------------------------------
# Classification
# --------------------------------------------------------------------------

def is_bot(login):
    return (login in BOT_LOGINS or login.endswith("[bot]") or login.startswith("app/"))


def author_group(login, association):
    if is_bot(login):
        return "automation"
    if login in DOCS_TEAM:
        return "docs-team"
    if login.startswith(MDB_PREFIX) or association == "MEMBER":
        return "mdb"
    return "external"


def parse_ts(s):
    return datetime.datetime.strptime(s, "%Y-%m-%dT%H:%M:%SZ").replace(tzinfo=datetime.timezone.utc)


def age_days(updated, today, calendar=False):
    """Days since `updated` (a date) up to `today`: calendar days, or Mon-Fri days."""
    if calendar:
        return max((today - updated).days, 0)
    days = 0
    d = updated
    while d < today:
        d += datetime.timedelta(days=1)
        if d.weekday() < 5:
            days += 1
    return days


def bucket(pr, age, threshold):
    if not pr.get("labels"):
        return "attention"
    return "flight" if age <= threshold else "stale"


# --------------------------------------------------------------------------
# Columns
# --------------------------------------------------------------------------

DECISIVE = {"APPROVED": "approved", "CHANGES_REQUESTED": "changes requested", "DISMISSED": "dismissed"}


def review_states(pr):
    """Reviewer login -> latest state. A decisive state stands until another replaces it;
    the PR author's own thread replies (COMMENTED reviews) don't count."""
    me = (pr.get("author") or {}).get("login")
    latest = {}
    for r in pr.get("reviews") or []:
        login = (r.get("author") or {}).get("login", "ghost")
        state = r.get("state", "")
        # The author's replies in review threads are COMMENTED reviews: not a review.
        if state == "PENDING" or login == me:
            continue
        prev = latest.get(login)
        # A decisive state stands until another decisive state replaces it.
        if state in DECISIVE or prev is None or prev not in DECISIVE:
            latest[login] = state
    return latest


def requested_reviewers(pr):
    """(user logins, team slugs/names) with a pending review request."""
    users, teams = [], []
    for rr in pr.get("reviewRequests") or []:
        if rr.get("login"):
            users.append(rr["login"])
        elif rr.get("slug") or rr.get("name"):
            teams.append(rr.get("slug") or rr.get("name"))
    return users, teams


def review_text(pr):
    latest = review_states(pr)
    parts = [f"{login} {DECISIVE.get(s, 'commented')}" for login, s in latest.items()]
    users, teams = requested_reviewers(pr)
    requested = users + teams
    if requested:
        parts.append("requested: " + ", ".join(requested))
    if pr.get("isDraft"):
        parts.append("draft")
    return "; ".join(parts) or "none"


FAIL = {"FAILURE", "TIMED_OUT", "CANCELLED", "ACTION_REQUIRED", "STARTUP_FAILURE", "ERROR"}
PENDING = {"IN_PROGRESS", "QUEUED", "PENDING", "WAITING", "REQUESTED", "EXPECTED"}


def check_names(pr):
    failing, pending = [], []
    for c in pr.get("statusCheckRollup") or []:
        name = c.get("name") or c.get("context") or "check"
        result = c.get("conclusion") or c.get("state") or ""
        status = c.get("status") or ""
        if result in FAIL:
            failing.append(name)
        elif status in PENDING or result in PENDING:
            pending.append(name)
    return sorted(set(failing)), sorted(set(pending))


MERGE_WORDS = {
    "CLEAN": "clean", "HAS_HOOKS": "clean", "DIRTY": "conflicts", "BEHIND": "behind",
    "BLOCKED": "blocked", "DRAFT": "draft", "UNSTABLE": "unstable", "UNKNOWN": "unknown",
}


MAX_CHECK_NAMES = 2


def review_marker(pr):
    """`changes requested` or `approved` from reviews, for the narrow Merge column."""
    states = set(review_states(pr).values())
    if "CHANGES_REQUESTED" in states:
        return "changes requested"
    if "APPROVED" in states:
        return "approved"
    return ""


def merge_text(pr, awaiting=0):
    """Draft, review marker, merge state, then why: e.g. `approved; checks fail: fragcheck`.
    `awaiting` is the count of runs awaiting approval, or None if the lookup failed."""
    word = MERGE_WORDS.get(pr.get("mergeStateStatus") or "UNKNOWN", "unknown")
    failing, pending = check_names(pr)
    explained = failing or pending or awaiting
    parts = []
    if pr.get("isDraft") or word == "draft":
        parts.append("draft")
    marker = review_marker(pr)
    if marker:
        parts.append(marker)
    if word == "draft" or (word == "unstable" and explained):
        pass
    elif word == "clean" and parts:
        pass                       # "draft" / "approved" already says it; keep the cell short
    else:
        parts.append(word)
    if failing:
        shown = failing[:MAX_CHECK_NAMES]
        more = len(failing) - len(shown)
        parts.append("checks fail: " + ", ".join(shown) + (f" +{more} more" if more else ""))
    elif pending:
        parts.append("checks pending")
    if awaiting:
        parts.append("CI awaiting approval")
    return "; ".join(parts)


def needs_run_lookup(pr):
    """UNSTABLE with nothing failing or pending in the rollup: look for runs awaiting approval."""
    failing, pending = check_names(pr)
    return pr.get("mergeStateStatus") == "UNSTABLE" and not failing and not pending


def short_date(s, today):
    d = parse_ts(s).date()
    return d.strftime("%m-%d") if d.year == today.year else d.isoformat()


def cell(text):
    """PR titles are written by anyone: keep them inert inside a table cell, and inert if
    the report is pasted into Slack or GitHub (no links, images, code, emphasis, @mentions)."""
    text = re.sub(r"\s+", " ", text or "").strip()
    text = re.sub(r"([\\`*_\[\]|!])", r"\\\1", text)
    text = text.replace("<", "&lt;").replace(">", "&gt;")
    return text.replace("@", "@\u2060")       # word joiner: no @mention, looks the same


def title_text(title, limit=40):
    title = re.sub(r"\s+", " ", title or "").strip()
    if len(title) > limit:
        title = title[:limit - 1].rstrip() + "…"
    return cell(title)


# --------------------------------------------------------------------------
# Report
# --------------------------------------------------------------------------

def build(prs, assoc, today, threshold=3, calendar=False, awaiting=None):
    awaiting = awaiting or {}
    rows = []
    for pr in prs:
        login = (pr.get("author") or {}).get("login", "ghost")
        updated = parse_ts(pr["updatedAt"]).date()
        age = age_days(updated, today, calendar)
        rows.append({
            "number": pr["number"],
            "url": pr.get("url", ""),
            "title": pr.get("title", ""),
            "author": login,
            "group": author_group(login, assoc.get(pr["number"], "")),
            "bucket": bucket(pr, age, threshold),
            "age": age,
            "createdAt": pr["createdAt"],
            "updatedAt": pr["updatedAt"],
            "labels": [l["name"] for l in pr.get("labels") or []],
            "base": pr.get("baseRefName", ""),
            "review": review_text(pr),
            "size": f"{pr.get('changedFiles', 0)} +{pr.get('additions', 0)}/−{pr.get('deletions', 0)}",
            "merge": merge_text(pr, awaiting.get(pr["number"], 0)),
            "review_marker": review_marker(pr),
            "requested": requested_reviewers(pr)[0],
            "requested_teams": requested_reviewers(pr)[1],
            "draft": bool(pr.get("isDraft")),
            "checks_failing": check_names(pr)[0],
        })
    return rows


def sort_rows(rows, bkt):
    if bkt == "attention":
        return sorted(rows, key=lambda r: r["createdAt"])
    if bkt == "flight":
        return sorted(rows, key=lambda r: r["updatedAt"], reverse=True)
    return sorted(rows, key=lambda r: r["updatedAt"])


# Display-only abbreviations that keep the tables narrow enough for a terminal.
# Filtering (--label, mine) and --json use the full names.
LABEL_SHORT = {"documentation": "docs", "release-notes": "rn"}


def author_text(login):
    return cell(login[len(MDB_PREFIX):] if login.startswith(MDB_PREFIX) else login)


def labels_text(labels):
    return cell(", ".join(LABEL_SHORT.get(l, l) for l in labels))


def table(rows, bkt, today):
    cols = ["PR", "Title", "Author", "Size", "Updated", "Labels", "Merge"]
    if bkt == "attention":
        cols.remove("Labels")
    out = ["| " + " | ".join(cols) + " |", "|" + " --- |" * len(cols)]
    for r in sort_rows(rows, bkt):
        values = {
            "PR": f"#{r['number']}",
            "Title": title_text(r["title"]),
            "Author": author_text(r["author"]),
            "Size": r["size"],
            "Updated": f"{short_date(r['updatedAt'], today)} ({r['age']}d)",
            "Labels": labels_text(r["labels"]),
            "Merge": cell(r["merge"]),
        }
        out.append("| " + " | ".join(values[c] for c in cols) + " |")
    return "\n".join(out)


def render(rows, today, threshold, calendar, groups, notes):
    unit = "calendar" if calendar else "working"
    counts = {b: sum(1 for r in rows if r["bucket"] == b) for b, _ in BUCKETS}
    lines = [
        f"# Open PRs in {REPO}, {today.isoformat()}",
        "",
        f"{len(rows)} open: {counts['attention']} need attention, {counts['flight']} in flight, "
        f"{counts['stale']} stale (threshold: {threshold} {unit} days).",
    ]
    for n in notes:
        lines += ["", f"> {n}"]
    for g, gname in GROUPS:
        if g not in groups:
            continue
        grows = [r for r in rows if r["group"] == g]
        lines += ["", f"## {gname} ({len(grows)})"]
        for b, bname in BUCKETS:
            brows = [r for r in grows if r["bucket"] == b]
            lines += ["", f"### {bname} ({len(brows)})", ""]
            lines.append(table(brows, b, today) if brows else "None.")
    return "\n".join(lines) + "\n"


# --------------------------------------------------------------------------
# Preflight
# --------------------------------------------------------------------------

def preflight(repo, gh=run_gh):
    """Return (lines, ok, member). ok=False stops the report; member=False is a warning."""
    lines = []
    if shutil.which("gh") is None and gh is run_gh:
        return (["FAIL gh installed: install the GitHub CLI, https://cli.github.com/"], False, False)
    v = gh(["--version"], check=False).stdout
    m = re.search(r"(\d+)\.(\d+)\.(\d+)", v or "")
    ver = tuple(int(x) for x in m.groups()) if m else (0, 0, 0)
    if ver < MIN_GH:
        lines.append(f"FAIL gh version {'.'.join(map(str, ver))}: need 2.4.0 or later; upgrade the GitHub CLI")
        return lines, False, False
    lines.append(f"PASS gh version {'.'.join(map(str, ver))}")
    # --hostname: a stale login on another GitHub host must not fail the check.
    if gh(["auth", "status", "--hostname", "github.com"], check=False).returncode != 0:
        lines.append("FAIL gh signed in: run `gh auth login`")
        return lines, False, False
    lines.append("PASS gh signed in")
    if gh(["api", f"repos/{repo}", "--jq", ".full_name"], check=False).returncode != 0:
        lines.append(f"FAIL read {repo}: check network access to api.github.com and `gh auth status`")
        return lines, False, False
    lines.append(f"PASS read {repo}")
    member = is_org_member(gh)
    if member:
        lines.append(f"PASS member of {ORG}")
    else:
        lines.append(f"WARN member of {ORG}: not confirmed. Run `gh auth refresh -s read:org`. "
                     "Without it, MDB developers without the mariadb- prefix are listed as External.")
    return lines, True, member


def today_utc():
    return datetime.datetime.now(datetime.timezone.utc).date()


# --------------------------------------------------------------------------
# Main
# --------------------------------------------------------------------------

def non_negative_int(value):
    try:
        n = int(value)
    except ValueError:
        raise argparse.ArgumentTypeError(f"not a whole number: {value}")
    if n < 0:
        raise argparse.ArgumentTypeError(f"must be 0 or more: {value}")
    return n


def main(argv=None):
    ap = argparse.ArgumentParser(description="Open-PR report for mariadb-docs (read-only).")
    ap.add_argument("group", nargs="?", default="all",
                    choices=["all", "docs-team", "mdb", "external", "automation", "mine"])
    ap.add_argument("--days", type=non_negative_int, default=3)
    ap.add_argument("--calendar", action="store_true")
    ap.add_argument("--label")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--repo", default=REPO, help=argparse.SUPPRESS)
    args = ap.parse_args(argv)

    try:
        lines, ok, member = preflight(args.repo)
        if args.check or not ok:
            if args.json:
                print(json.dumps({"ok": ok, "checks": lines}, indent=2))
            else:
                print("\n".join(lines))
            return 0 if ok else 1

        prs = fetch_prs(args.repo)
        notes = []
        if len(prs) >= PR_LIMIT:
            notes.append(f"Fetched only the newest {PR_LIMIT} open PRs; older PRs are missing.")
        if not member:
            notes.append(f"Membership in {ORG} not confirmed: MDB developers without the "
                         "mariadb- prefix are listed as External.")
        rest = fetch_rest(args.repo)
        assoc = {n: a for n, (a, _) in rest.items()}
        if args.label:
            prs = [p for p in prs if any(l["name"] == args.label for l in p.get("labels") or [])]
            notes.append(f"Only PRs labeled `{args.label}`.")
        requery_unknown(prs, args.repo)
        awaiting = {p["number"]: awaiting_approval(args.repo, rest.get(p["number"], ("", ""))[1])
                    for p in prs if needs_run_lookup(p)}
        unchecked = sorted(n for n, c in awaiting.items() if c is None)
        if unchecked:
            notes.append("Couldn't check for CI awaiting approval on "
                         + ", ".join(f"#{n}" for n in unchecked)
                         + " (GitHub API error or rate limit): their Merge shows `unstable`.")

        today = today_utc()
        rows = build(prs, assoc, today, args.days, args.calendar, awaiting)
        groups = [g for g, _ in GROUPS]
        if args.group == "mine":
            me = current_login()
            teams = my_teams()
            if teams is None:
                teams = set()
                notes.append(f"Couldn't read your {ORG} teams: review requests to a team are not included.")
            rows = [r for r in rows if r["author"] == me or me in r["requested"]
                    or any(t.lower() in teams for t in r["requested_teams"])]
            notes.append(f"Only PRs by {me} or with a review requested from {me} or one of your teams.")
        elif args.group != "all":
            groups = [args.group]
            rows = [r for r in rows if r["group"] == args.group]

        if args.json:
            print(json.dumps({"date": today.isoformat(), "threshold": args.days,
                              "calendar": args.calendar, "notes": notes, "prs": rows}, indent=2))
        else:
            sys.stdout.write(render(rows, today, args.days, args.calendar, groups, notes))
        return 0
    except GhError as e:
        if args.json:
            print(json.dumps({"ok": False, "error": str(e)}, indent=2))
        else:
            print(f"ERROR {e}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
