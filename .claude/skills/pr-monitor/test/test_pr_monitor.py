"""Tests for pr-monitor.py. No network: gh is replaced by a fake.

    python3 -m unittest discover -s .claude/skills/pr-monitor/test -v
"""

import contextlib
import datetime
import importlib.util
import io
import json
import os
import re
import subprocess
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
_spec = importlib.util.spec_from_file_location("pr_monitor", os.path.join(HERE, "..", "pr-monitor.py"))
pm = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(pm)

REPO = pm.REPO


def pr(number, login, labels=(), updated="2026-12-18T09:00:00Z", created="2026-12-10T09:00:00Z",
       merge="CLEAN", reviews=(), requests=(), draft=False, checks=(), title=None, base="main"):
    return {
        "number": number, "title": title or f"PR {number}", "url": f"https://example/{number}",
        "author": {"login": login}, "labels": [{"name": l} for l in labels], "isDraft": draft,
        "createdAt": created, "updatedAt": updated, "baseRefName": base,
        "additions": 10, "deletions": 2, "changedFiles": 1,
        "reviews": [{"author": {"login": a}, "state": s} for a, s in reviews],
        "reviewRequests": [{"slug": r[5:]} if r.startswith("team:") else {"login": r} for r in requests],
        "mergeStateStatus": merge, "statusCheckRollup": list(checks),
    }


# Friday 2026-12-18, the date the design was checked against.
TODAY = datetime.date(2026, 12, 18)

FIXTURE = [
    pr(1, "github-actions", labels=["automated"]),
    pr(2, "mariadb-IgorGusev"),                                             # docs team, no label
    pr(3, "dbart", labels=["doc-tools"], updated="2026-12-15T09:00:00Z"),   # 3 working days: in flight
    pr(4, "mariadb-stefan-hinz", labels=["documentation"], updated="2026-12-11T09:00:00Z"),  # stale
    pr(5, "mariadb-salle", labels=["documentation"]),                       # MDB by prefix
    pr(6, "9EOR9", labels=["release-notes"], updated="2026-11-16T09:00:00Z"),  # MDB by membership
    pr(7, "ParadoxV5", labels=["documentation"]),                           # external: contributor
    pr(8, "AndyGriff72", merge="UNSTABLE", title="Evil | <b>title</b>"),    # external, no label
]
ASSOC = {1: "CONTRIBUTOR", 2: "MEMBER", 3: "MEMBER", 4: "MEMBER", 5: "MEMBER",
         6: "MEMBER", 7: "CONTRIBUTOR", 8: "FIRST_TIME_CONTRIBUTOR"}


class ReadOnlyGuard(unittest.TestCase):
    ALLOWED = [
        ["--version"],
        ["auth", "status"],
        ["auth", "status", "--hostname", "github.com"],
        ["api", "--paginate", "user/teams", "--jq", ".[] | .slug"],
        ["pr", "list", "--repo", REPO, "--state", "open"],
        ["pr", "view", "12", "--repo", REPO, "--json", "mergeStateStatus"],
        ["api", "user", "--jq", ".login"],
        ["api", "user/memberships/orgs/mariadb-corporation", "--jq", ".state"],
        ["api", f"repos/{REPO}", "--jq", ".full_name"],
        ["api", "--paginate", f"repos/{REPO}/pulls?state=open&per_page=100", "--jq", ".[] | .number"],
        ["api", f"repos/{REPO}/actions/runs?head_sha=abc&status=action_required", "--jq", ".total_count"],
    ]
    DENIED = [
        ["pr", "edit", "12", "--add-label", "documentation"],
        ["pr", "comment", "12", "--body", "x"],
        ["pr", "merge", "12"],
        ["pr", "review", "12", "--approve"],
        ["issue", "comment", "12"],
        ["api", "-X", "POST", f"repos/{REPO}/issues/12/labels"],
        ["api", "--method", "PATCH", f"repos/{REPO}/pulls/12"],
        ["api", "--method=DELETE", f"repos/{REPO}/pulls/12"],
        ["api", f"repos/{REPO}/issues/12/comments", "-f", "body=x"],
        ["api", f"repos/{REPO}/issues/12/labels", "-F", "labels[]=x"],
        ["api", f"repos/{REPO}/issues/12/comments", "--input", "body.json"],
        ["api", f"repos/{REPO}/issues/12/comments", "--input=body.json"],
        ["api", f"repos/{REPO}/issues/12/comments", "--field=body=x"],
        ["api", f"repos/{REPO}/issues/12/comments", "--raw-field=body=x"],
        ["api", f"repos/{REPO}/issues/12/comments", "-fbody=x"],
        ["api", "-XPOST", f"repos/{REPO}/issues/12/labels"],
        ["api", f"repos/{REPO}/pulls/12", "-H", "X-HTTP-Method-Override: PATCH"],
        ["api", f"repos/{REPO}/pulls/12", "--header=X-HTTP-Method-Override: PATCH"],
        ["api", "user/teams/x", "-X", "PUT"],
        ["api", "user/repos"],
        ["api", "graphql", "-f", "query=mutation{}"],
        ["api", "orgs/mariadb-corporation/members"],
    ]

    def test_allowed(self):
        for args in self.ALLOWED:
            pm.check_read_only(args)

    def test_denied(self):
        for args in self.DENIED:
            with self.assertRaises(ValueError, msg=args):
                pm.check_read_only(args)


class Classification(unittest.TestCase):
    def test_groups(self):
        expected = {1: "automation", 2: "docs-team", 3: "docs-team", 4: "docs-team",
                    5: "mdb", 6: "mdb", 7: "external", 8: "external"}
        for p in FIXTURE:
            self.assertEqual(pm.author_group(p["author"]["login"], ASSOC[p["number"]]),
                             expected[p["number"]], p["number"])

    def test_bots(self):
        for login in ["github-actions", "dependabot", "renovate[bot]", "app/some-app"]:
            self.assertEqual(pm.author_group(login, "NONE"), "automation", login)

    def test_working_days(self):
        d = datetime.date
        self.assertEqual(pm.age_days(d(2026, 12, 15), TODAY), 3)            # Tue -> Fri
        self.assertEqual(pm.age_days(d(2026, 12, 11), TODAY), 5)            # Fri -> Fri
        self.assertEqual(pm.age_days(d(2026, 12, 17), d(2026, 12, 21)), 2)  # Thu -> Mon
        self.assertEqual(pm.age_days(d(2026, 12, 19), d(2026, 12, 21)), 1)  # Sat -> Mon
        self.assertEqual(pm.age_days(TODAY, TODAY), 0)
        self.assertEqual(pm.age_days(d(2026, 12, 17), d(2026, 12, 21), calendar=True), 4)

    def test_buckets(self):
        rows = {r["number"]: r["bucket"] for r in pm.build(FIXTURE, ASSOC, TODAY)}
        self.assertEqual(rows, {1: "flight", 2: "attention", 3: "flight", 4: "stale",
                                5: "flight", 6: "stale", 7: "flight", 8: "attention"})

    def test_three_day_boundary(self):
        # Fri 2026-12-18: updated Tue 12-15 = 3 working days (In flight), Mon 12-14 = 4 (Stale).
        prs = [pr(1, "dbart", labels=["x"], updated="2026-12-15T23:59:59Z"),
               pr(2, "dbart", labels=["x"], updated="2026-12-14T00:00:00Z")]
        rows = {r["number"]: (r["age"], r["bucket"]) for r in pm.build(prs, {}, TODAY)}
        self.assertEqual(rows, {1: (3, "flight"), 2: (4, "stale")})

    def test_threshold_option(self):
        rows = {r["number"]: r["bucket"] for r in pm.build(FIXTURE, ASSOC, TODAY, threshold=2)}
        self.assertEqual(rows[3], "stale")


class Columns(unittest.TestCase):
    def test_review_latest_decisive_state(self):
        p = pr(1, "a", reviews=[("x", "CHANGES_REQUESTED"), ("x", "COMMENTED"), ("y", "COMMENTED"),
                                ("z", "COMMENTED"), ("z", "APPROVED"), ("a", "COMMENTED")],
               requests=["w"], draft=True)
        self.assertEqual(pm.review_text(p),
                         "x changes requested; y commented; z approved; requested: w; draft")

    def test_review_none(self):
        self.assertEqual(pm.review_text(pr(1, "a")), "none")

    def test_merge(self):
        fail = [{"name": "fragcheck", "conclusion": "FAILURE", "status": "COMPLETED"},
                {"name": "lint", "conclusion": "SUCCESS", "status": "COMPLETED"}]
        pending = [{"context": "GitBook", "state": "PENDING"}]
        self.assertEqual(pm.merge_text(pr(1, "a", merge="UNSTABLE", checks=fail)), "checks fail: fragcheck")
        self.assertEqual(pm.merge_text(pr(1, "a", merge="UNSTABLE", checks=pending)), "checks pending")
        self.assertEqual(pm.merge_text(pr(1, "a", merge="UNSTABLE"), awaiting=3), "CI awaiting approval")
        self.assertEqual(pm.merge_text(pr(1, "a", merge="UNSTABLE")), "unstable")
        self.assertEqual(pm.merge_text(pr(1, "a", merge="DIRTY", checks=fail)),
                         "conflicts; checks fail: fragcheck")
        self.assertEqual(pm.merge_text(pr(1, "a", merge="CLEAN")), "clean")

    def test_merge_draft(self):
        # GitHub reports drafts as CLEAN; the draft flag must still show.
        self.assertEqual(pm.merge_text(pr(1, "a", merge="CLEAN", draft=True)), "draft")
        self.assertEqual(pm.merge_text(pr(1, "a", merge="DRAFT", draft=True)), "draft")
        self.assertEqual(pm.merge_text(pr(1, "a", merge="DIRTY", draft=True)), "draft; conflicts")

    def test_merge_review_marker(self):
        approved = [("x", "APPROVED")]
        self.assertEqual(pm.merge_text(pr(1, "a", reviews=approved)), "approved")
        self.assertEqual(pm.merge_text(pr(1, "a", reviews=approved, merge="BLOCKED")), "approved; blocked")
        fail = [{"name": "fragcheck", "conclusion": "FAILURE"}]
        self.assertEqual(pm.merge_text(pr(1, "a", reviews=approved, merge="UNSTABLE", checks=fail)),
                         "approved; checks fail: fragcheck")
        mixed = [("x", "APPROVED"), ("y", "CHANGES_REQUESTED")]
        self.assertEqual(pm.merge_text(pr(1, "a", reviews=mixed)), "changes requested")
        # A later comment doesn't undo an approval; the author's own replies don't count.
        self.assertEqual(pm.merge_text(pr(1, "a", reviews=[("x", "APPROVED"), ("x", "COMMENTED")])), "approved")
        self.assertEqual(pm.merge_text(pr(1, "a", reviews=[("a", "APPROVED")])), "clean")

    def test_merge_long_check_list(self):
        checks = [{"name": n, "conclusion": "FAILURE"} for n in ["a", "b", "c", "d"]]
        self.assertEqual(pm.merge_text(pr(1, "x", merge="UNSTABLE", checks=checks)), "checks fail: a, b +2 more")

    def test_merge_lookup_failed(self):
        # awaiting=None: the lookup failed, so UNSTABLE stays unexplained rather than hidden.
        self.assertEqual(pm.merge_text(pr(1, "a", merge="UNSTABLE"), awaiting=None), "unstable")

    def test_title_is_inert(self):
        self.assertEqual(pm.title_text("Evil | <b>x</b>\nnext"), "Evil \\| &lt;b&gt;x&lt;/b&gt; next")
        self.assertEqual(pm.cell("[a](u) ![i](u) `c` *e* @bob"),
                         "\\[a\\](u) \\!\\[i\\](u) \\`c\\` \\*e\\* @\u2060bob")
        self.assertTrue(pm.title_text("x" * 200).endswith("…"))
        self.assertEqual(len(pm.title_text("x" * 200)), 40)

    def test_display_abbreviations(self):
        self.assertEqual(pm.author_text("mariadb-salle"), "salle")
        self.assertEqual(pm.author_text("dbart"), "dbart")
        self.assertEqual(pm.labels_text(["documentation", "release-notes", "gridgain"]), "docs, rn, gridgain")


class FakeGh:
    """Stands in for subprocess.run(["gh", ...]); records every call."""

    def __init__(self, member=True, version="gh version 2.4.0 (2022-03-23)\n", signed_in=True,
                 repo_ok=True, runs_ok=True, teams="docs\n"):
        self.calls = []
        self.member = member
        self.version, self.signed_in, self.repo_ok, self.runs_ok, self.teams = (
            version, signed_in, repo_ok, runs_ok, teams)

    def __call__(self, cmd, capture_output=True, text=True):
        args = cmd[1:]
        self.calls.append(args)
        out, rc = "", 0
        if args == ["--version"]:
            out = self.version
        elif args[:2] == ["auth", "status"]:
            rc = 0 if self.signed_in else 1
        elif args[0] == "api" and "user/teams" in args:
            out, rc = (self.teams, 0) if self.teams is not None else ("", 1)
        elif args[:2] == ["pr", "list"]:
            out = json.dumps(FIXTURE)
        elif args[:2] == ["pr", "view"]:
            out = json.dumps({"mergeStateStatus": "CLEAN"})
        elif args[0] == "api" and "--paginate" in args:
            out = "".join(f"{n}\t{a}\tsha{n}\n" for n, a in ASSOC.items())
        elif args[0] == "api" and "actions/runs" in args[1]:
            out, rc = ("2\n" if "sha8" in args[1] else "0\n", 0) if self.runs_ok else ("", 1)
        elif args[0] == "api" and args[1].startswith("user/memberships"):
            out, rc = ("active\n", 0) if self.member else ("", 1)
        elif args[0] == "api" and args[1] == "user":
            out = "mariadb-IgorGusev\n"
        elif args[0] == "api" and args[1].startswith("repos/"):
            out, rc = (REPO + "\n", 0) if self.repo_ok else ("", 1)
        return subprocess.CompletedProcess(cmd, rc, out, "")


class EndToEnd(unittest.TestCase):
    def run_main(self, argv, member=True, **fake_opts):
        fake = FakeGh(member, **fake_opts)
        saved = (pm.subprocess.run, pm.shutil.which, pm.time.sleep, pm.today_utc)
        pm.subprocess.run, pm.shutil.which, pm.time.sleep = fake, (lambda _: "/usr/bin/gh"), (lambda _: None)
        pm.today_utc = lambda: TODAY
        buf = io.StringIO()
        try:
            with contextlib.redirect_stdout(buf):
                rc = pm.main(argv)
        finally:
            pm.subprocess.run, pm.shutil.which, pm.time.sleep, pm.today_utc = saved
        return rc, buf.getvalue(), fake.calls

    def test_report(self):
        rc, out, calls = self.run_main([])
        self.assertEqual(rc, 0)
        for heading in ["## Automation (1)", "## Docs team (3)", "## MDB developers (2)", "## External (2)"]:
            self.assertIn(heading, out)
        self.assertEqual(out.count("### Needs attention"), 4)
        self.assertEqual(out.count("None."), 4)
        # Needs attention tables drop the Labels column; the others keep it.
        attention = out.split("## Docs team")[1].split("### In flight")[0]
        self.assertNotIn("| Labels |", attention)
        self.assertIn("| Labels |", out.split("### In flight")[1])
        self.assertIn("CI awaiting approval", out)
        self.assertIn("Evil \\| &lt;b&gt;title&lt;/b&gt;", out)

    def test_gh_called_only_through_the_guard(self):
        # run_gh() checks every call; make sure nothing else in the script starts a process.
        with open(os.path.join(HERE, "..", "pr-monitor.py")) as f:
            src = f.read()
        self.assertEqual(len(re.findall(r"subprocess\.\w+\(", src)), 1)
        self.assertEqual(len(re.findall(r"\bos\.(system|popen|exec\w*|spawn\w*)\(", src)), 0)
        run_gh = src.split("def run_gh(")[1].split("\ndef ")[0]
        self.assertIn("check_read_only(args)", run_gh)
        self.assertIn("subprocess.run(", run_gh)

    def test_preflight_failures(self):
        cases = [
            (dict(version="gh version 2.3.0 (2021-11-30)\n"), "FAIL gh version 2.3.0"),
            (dict(signed_in=False), "FAIL gh signed in"),
            (dict(repo_ok=False), f"FAIL read {REPO}"),
        ]
        for opts, line in cases:
            rc, out, calls = self.run_main([], **opts)
            self.assertEqual(rc, 1, opts)
            self.assertIn(line, out, opts)
            self.assertFalse(any(a[:2] == ["pr", "list"] for a in calls), opts)

    def test_preflight_failure_as_json(self):
        rc, out, _ = self.run_main(["--json"], signed_in=False)
        self.assertEqual(rc, 1)
        data = json.loads(out)
        self.assertFalse(data["ok"])
        self.assertIn("FAIL gh signed in: run `gh auth login`", data["checks"])

    def test_run_lookup_failure_is_reported(self):
        rc, out, _ = self.run_main([], runs_ok=False)
        self.assertEqual(rc, 0)
        self.assertIn("Couldn't check for CI awaiting approval on #8", out)
        self.assertNotIn("CI awaiting approval |", out)

    def test_negative_days_rejected(self):
        with contextlib.redirect_stderr(io.StringIO()), self.assertRaises(SystemExit):
            pm.main(["--days", "-1"])

    def test_check_only(self):
        rc, out, calls = self.run_main(["--check"])
        self.assertEqual(rc, 0)
        self.assertIn("PASS member of mariadb-corporation", out)
        self.assertFalse(any(a[:2] == ["pr", "list"] for a in calls))

    def test_not_a_member_warns_but_runs(self):
        rc, out, _ = self.run_main([], member=False)
        self.assertEqual(rc, 0)
        self.assertIn("Membership in mariadb-corporation not confirmed", out)

    def test_mine(self):
        rc, out, _ = self.run_main(["mine"])
        self.assertEqual(rc, 0)
        self.assertIn("| #2 |", out)
        self.assertNotIn("| #3 |", out)
        self.assertNotIn("| #9 |", out)

    def test_mine_team_request(self):
        FIXTURE.append(pr(9, "AndyGriff72", labels=["documentation"], requests=["team:docs"]))
        try:
            _, out, _ = self.run_main(["mine"])
            self.assertIn("| #9 |", out)
            _, out, _ = self.run_main(["mine"], teams=None)
            self.assertNotIn("| #9 |", out)
            self.assertIn("Couldn't read your mariadb-corporation teams", out)
        finally:
            FIXTURE.pop()

    def test_label_filter(self):
        rc, out, _ = self.run_main(["--label", "doc-tools"])
        self.assertIn("| #3 |", out)
        self.assertNotIn("| #4 |", out)

    def test_json(self):
        rc, out, _ = self.run_main(["--json", "external"])
        data = json.loads(out)
        self.assertEqual(sorted(p["number"] for p in data["prs"]), [7, 8])


if __name__ == "__main__":
    unittest.main()
