# Cookbook: pre-PR checklist

Run these checks **before committing / opening a PR** so the build passes on the first push.
They mirror the GitHub Actions that gate every PR. The fastest path is the **`docs-check`**
skill, which runs them for you; this page documents what it does and how to run them by hand.

## What CI checks

| Check | Tool | Workflow |
|-------|------|----------|
| Spelling (content + filenames) | `codespell` | `codespell.yml` |
| Broken links | `lychee` | `link-check-pr.yml` |
| Heading anchors | `fragcheck.py new` | `fragcheck-pr.yml` |
| GitBook includes | `includecheck.sh --stdin0` | `includecheck-pr.yml` |
| Relative links into another space, space links ending in `.md` | `crossspacecheck.py new` | `crossspacecheck-pr.yml` |
| Mermaid edge-label contrast | `mermaidcheck.py --stdin0` | `mermaidcheck-pr.yml` |
| Page descriptions (length, Markdown, title repeat) | `desccheck.py --stdin0` | `desccheck-pr.yml` |
| Railroad-diagram dark-mode card | `railroadcheck.py --stdin0` | `railroadcheck-pr.yml` |
| Nav coverage (orphaned pages) | `navcheck.py new` | `navcheck-pr.yml` |
| Published URL matches file path | `urlcheck.py new` | `urlcheck-pr.yml` |
| Gutted pages (net line loss) | `shrinkcheck.py` | `shrinkcheck-pr.yml` |
| Alias expansion | sed (auto-commit) | `expand-gitbook-aliases.yml` |
| Help-tables regen | Python | `generate-help-tables.yml` |

Only the first eleven can fail your PR; aliases and help-tables are regenerated automatically.

The heading-anchor gate arrived in DOCS-6524 and the other three in DOCS-6586: **every check in
the table above has a CI counterpart**, so a finding on your machine is a finding CI will repeat.
One check has none. `doc-lint.sh` also refuses a NEW link into the **retired Knowledge Base**
(the `/kb/` paths on the `mariadb.com` host), whose redirects lychee follows to a 200 while
roughly half of them drop the slug and land the reader on the docs search page (DOCS-6609) —
and that one runs **only locally**, so a clean PR is not evidence that nobody added one. The
check greps for the host-and-path pair, which is why this page spells it in two pieces. Two consequences worth knowing:

- **It is no longer only a local check.** Before, the anchor gate ran only via `/precommit`, the
  `docs-check` skill, and the Claude Code pre-commit hook — and that hook covers only commits
  Claude Code makes through the Bash tool, so a hand-written `git commit`, an IDE commit, or a
  GitBook-UI edit bypassed it entirely. Now the same check runs on every PR touching `*.md`.
- **A nightly digest (`nightly-fragcheck.yml`) covers what a PR trigger cannot.** GitBook-UI
  edits sync straight back to Git, and the alias-expansion bot rewrites links *after* the PR gate
  ran green. The nightly re-runs the same command against a rolling 24-hour base (72 hours on
  Monday, so the weekend is covered) and posts to Slack only when something broke, plus a Monday
  heartbeat so silence stays meaningful. It is
  read-only: it files nothing, and triage stays a human decision.
- **A second nightly digest (`nightly-timeless.yml`, DOCS-6640) reports undated product claims**
  — "currently in beta", "not currently supported", "coming soon", "at the time of writing" —
  added in the last 24 hours, using `.claude/hooks/timeless.py new`. It is advisory by design and
  is **not** part of `doc-lint.sh` or any PR gate: "currently" is usually right ("the currently
  connected clients"), so a blocking check would fire on correct prose. Run
  `timeless.py check <file>` yourself when editing product-status wording.
- **A third nightly digest (`nightly-aliascheck.yml`, DOCS-6588) reports GitBook aliases left
  unexpanded** in a link target by the last 24 hours of commits. The PR workflow only sees files
  a PR changed, so an alias that arrives by GitBook-UI edit or direct push would otherwise
  publish as a 404 with nothing to report it. It runs `.claude/hooks/expand-aliases.py --base`,
  the same script you can run locally, and it never rewrites anything.
- **A fourth nightly digest (`nightly-gitbook-edits.yml`, DOCS-6914) lists every GitBook-UI
  edit** for a person to review, with the `run-doc-gates.sh` results for each commit. Unlike the
  other three it posts every edit, not only the failing ones. The review routine is in
  [cookbook-gitbook-edit-review.md](cookbook-gitbook-edit-review.md).
- **A fifth nightly digest (`nightly-postdownload.yml`, DOCS-6882) reports release notes pages
  that reached `main` without their Post Download page** or its `platform/SUMMARY.md` entry. The
  PR gate (`postdownload-pr.yml`) is only advisory on a fork PR, and it never sees GitBook-UI
  edits or direct pushes, so a page can still land without one. The nightly runs
  `.claude/hooks/postdownload.py new` against a **fixed** baseline, the commit where that gate
  landed, rather than a rolling window. A finding therefore repeats every weekday until someone
  adds the page or a `no-standalone:` register entry. The same digest runs
  `postdownload.py pending` and reports any `pending-postdownload:` entry that has been on `main`
  for more than five days, so a follow-up Post Download PR that never happens doesn't stay
  hidden behind its exemption (DOCS-6962).

## 1. Spelling + links + includes + orphans + gutted pages — `doc-lint.sh`

The codespell and lychee invocations that mirror CI live in **one** place,
`.claude/hooks/doc-lint.sh`. Run it instead of re-typing the flags:

```bash
# Install the tools once:
pipx install codespell                                   # spelling
# lychee: cargo install lychee  (or brew / docker) — https://github.com/lycheeverse/lychee

# For a PR, check your WHOLE branch diff (not just staged) — this matches what CI lints:
git diff --name-only origin/main...HEAD -- '*.md' '*.html' \
  | xargs -r .claude/hooks/doc-lint.sh
```

`doc-lint.sh` runs codespell and lychee with the exact CI-mirroring flags/excludes (defined
only in that script), exits non-zero on a real failure, and prints a `SKIPPED` notice for any
tool that isn't installed (CI still runs it).

It also resolves every relative `{% include %}` in the file set and fails on a **missing target**
or one that **crosses a space boundary**. `{% include %}` is GitBook template syntax, not a
Markdown link, so lychee is blind to it and a dead include just renders as nothing, silently
dropping a section from the page. It needs no external tool, so it never SKIPs. (Added in
DOCS-6372, which found two live cases this way.)

Since DOCS-6586 this one **is** gated in CI, by `includecheck-pr.yml`, and the resolver itself
lives in `.claude/hooks/includecheck.sh` — `doc-lint.sh` delegates to it so both callers share
one implementation. Two differences from the local run are worth knowing:

* **CI checks the whole tree, not your changed files.** Deleting or renaming one shared target
  under `<space>/.gitbook/includes/` breaks every page that includes it, and those pages are not
  in your diff — removing `platform/.gitbook/includes/most-recent-10.11.md` breaks 20
  post-download pages. So CI can fail on a page you never opened; that is the point, not a bug.
  Reproduce it exactly with:

  ```bash
  git ls-files -z -- '*.md' '*.html' | .claude/hooks/includecheck.sh --stdin0
  ```

* **There is no acknowledgment path, deliberately.** Unlike the shrink and orphan guards, a dead
  include has no legitimate form — fix the path, restore the target, or use the by-ID form for a
  genuinely cross-space snippet.

The same rule applies to links: `crossspacecheck.py` fails a **relative link that leaves its own
space**, such as `../../../../server/...` (DOCS-7156). It resolves on disk, so lychee passes it,
but it addresses the target by its file path and breaks when that file moves. Write a space link,
`{alias}/<published path>`, instead ([link-aliases.md](link-aliases.md)); the message names the
alias. It checks Markdown links, reference definitions, and `href`, `src`, and content-ref `url`
attributes, and skips code. It's history-aware, because the MaxScale pages still carry some that
also need fixing in the MaxScale source: `new` fails only on a link the file didn't already have
at `DOC_LINT_BASE`. Like the include check it has no acknowledgment path. Gated in CI by
`crossspacecheck-pr.yml`; `crossspacecheck.py check` lists every one in the tree.

The same script also fails a **space link whose path ends in `.md`** (DOCS-7195), as an alias,
`{server}/x/page.md`, or expanded, `https://app.gitbook.com/s/<id>/x/page.md`. A space link
addresses the published path, which has no extension, so GitBook leaves that link as a raw
app.gitbook.com URL instead of linking to the page, and the expansion doesn't strip the `.md`.
Drop it, and for a `README.md` link to its folder.

It also gates **heading anchors** — links of the form `page.md#some-heading`. This one is
history-aware: it reports only anchors that resolved at `DOC_LINT_BASE` (default `HEAD`) and are
dead in the working tree, because the repo carries ~1,272 pre-existing dead anchors and a plain
check would fail every PR on breakage it did not introduce. It also scans the whole tree instead
of the changed files, since renaming a heading breaks inbound links from pages the commit never
touched — so findings naming files you did not edit are the check working, not noise.

**CI runs this exact command too** (`fragcheck-pr.yml`, base = the PR base), so a finding here is
a finding there. One difference is deliberate: locally, a base revision that cannot be checked
out is a SKIP that returns 0 — never block a commit over a missing baseline — whereas in CI it is
a hard failure, because a check that cannot run must not report success. Both workflows therefore
assert the base commit is present *before* invoking the script.

Enabling `--include-fragments` in lychee would *not* substitute for this. lychee's slugger is
GitHub-flavoured and GitBook's is not, so on `main` it produced 386 false positives (the anchor
resolves live) while missing 213 anchors that really are dead. Never delete a dot or a dash from
an anchor to satisfy it; check the rendered page instead, or run
`.claude/hooks/fragcheck.py validate <file>`, which compares computed anchors against the ids
the live site emits. `.claude/hooks/fragcheck.py check` prints the whole current inventory with a
suggested target for each mechanically fixable one.

**GitBook publishes a heading anchor for `##`, `###` and `####` only.** A `#####` heading
renders as a bold paragraph with no `id`, so it is not a link target at all. That matters when
you are repairing a dead anchor: adding the missing heading works only at `####` or shallower,
and promoting a bold pseudo-heading to `#####` produces a page that looks fixed and still sends
the reader to the top (DOCS-6503). A link pointing at one is reported `[unanchored-heading]` —
raise the heading or retarget the link at the enclosing section. A heading GitBook
transliterates and the checker cannot reproduce — `中国` publishes as `zhong-guo` — is listed by
`.claude/hooks/fragcheck.py risky` and reported `[uncertain-slug]` rather than guessed at.

The same gate catches one thing no link checker can: a heading that publishes **another
heading's** anchor. Duplicate a heading line for a new section, edit its text but leave its
`<a href="#x" id="x">` behind, and GitBook honours that explicit id over the text slug — the two
sections share one anchor, the second dedupes to `-1`, and neither owns the anchor a reader
expects. Every link still resolves, just to the wrong section (DOCS-6492), which is exactly why
no checker sees it. `.claude/hooks/fragcheck.py ids` lists them. A heading whose explicit id is a
deliberate historical KB anchor for its own text is **not** flagged, and must not be
"normalised" — those ids exist to keep old inbound links working.

Needs python3 and a git work tree — either missing is a SKIP — and costs about 14 seconds:

```bash
# skip it while iterating on wording
DOC_LINT_SKIP_FRAGMENTS=1 .claude/hooks/doc-lint.sh <files>
```

(Added in DOCS-6491.)

It also gates **orphaned pages** — a page file with no entry in its space's `SUMMARY.md`. GitBook
publishes only what `SUMMARY.md` lists, so such a page never renders, and no other check here can
see that: the markup is valid so codespell passes, the links resolve so lychee passes, and the
page is simply never built. There is no failing signal anywhere; the only symptom is a reader
reporting a missing page.

DOCS-6566 is the case. `dde0fb263` added four post-download pages (Server 12.3.3, 11.8.9, 11.4.13
and 10.11.19) and bumped their `most-recent-*.md` includes but never touched
`platform/SUMMARY.md`. All four sat unpublished for eight days with every gate green, until a
reader noticed. Replayed against that commit, the check names all four and fails.

Like the anchor gate it is history-aware, and for the same reason: the repo carries a standing
backlog of pre-existing orphans — 219 when DOCS-6586 was filed, 209 on 2026-09-04, **44** on
2026-09-17 as pages get listed — so an absolute check would fail every unrelated PR on breakage
it did not introduce. Take that figure fresh with `navcheck.py check`; do not quote it from
here. It reports only pages *newly* orphaned against `DOC_LINT_BASE` — added with no nav entry,
or de-listed while the file survives. Unlike the anchor gate it needs no worktree, so it costs
~40 ms and has no skip flag.

A deliberately unlisted page is legitimate, so this gate is acknowledged rather than silenced —
and since DOCS-6586 the acknowledgment is **checked in**, in `.claude/hooks/doc-lint-allow.yml`:

```yaml
orphan:
  - path: release-notes/enterprise-server/12.3/whats-new.md
    reason: "unreleased, hidden until beta ships — DOCS-6391"
```

That file, not an environment variable, is what the CI gate reads — and it is why the gate could
land at all: `DOC_LINT_ALLOW_ORPHAN` is an environment variable no PR author can set from a
branch. Putting it in the repo also puts the reason in the diff the reviewer already reads. See
[§ 1a](#id-1a.-the-acknowledgment-register) below for the format and the rules.

`DOC_LINT_ALLOW_ORPHAN='space/path/to/page.md'` still works for a one-off local run and is
unioned with the file; only the environment variable takes `all`. For triage,
`.claude/hooks/navcheck.py check [path ...]` prints the full current orphan inventory rather than
just the new ones, and `navcheck.py stale` runs only the register audit. (Added in DOCS-6567;
regression-tested and gated since DOCS-6586.)

One SKIP is worth knowing about, because it looks like a pass: if your checkout sits **nested
inside another git repository**, `new` skips with `is not the top of its git repository`. It has
to. The base side is read out of the object store, so in a nested tree git answers for the
*outer* repo, which has never heard of these files — every long-unlisted page would then be
reported as newly orphaned. `check` is unaffected; it reads only the working tree.

It also fails a page **newly published at a URL that doesn't match its file path** (DOCS-7069).
GitBook builds the URL from `SUMMARY.md` alone: the entry's nesting, any `## Group` heading above
it, and the lowercased file name, where a README.md takes its folder's name. So a page filed in
one folder and nested under another, a new group heading, or a capitalized file name all publish
fine, at a URL the repo doesn't show. A page nested under a space's home page publishes under
`readme/`. The message gives the path that would match. Moving the file there changes nothing
for readers, while changing the `SUMMARY.md` entry instead changes the URL and needs a redirect.
`.claude/hooks/urlcheck.py` has the derivation rules, proved against the GitBook API for every
synced page. Like the orphan gate it is history-aware (take the count of pre-existing mismatches
fresh with `urlcheck.py check`), needs no worktree, and is gated in CI by `urlcheck-pr.yml`. The
GridGain docs are not checked for now: their spaces, their release notes and clients, and
Control Center, until the GridGain docs team decides how to file them. A page synced from another repo that can only be fixed there
gets a `url-path:` entry in the register; `DOC_LINT_ALLOW_URL_PATH` is the local one-off.

Finally, it flags a **gutted page**: any file in the set that lost more than **40%** of its lines
*net* (deletions minus additions, minimum 20 lines lost, pre-image at least 30 lines) against
`DOC_LINT_BASE` (default `HEAD`). Gated in CI by `shrinkcheck-pr.yml` since DOCS-6586 — and that
is the point of gating it rather than leaving it to the hook: the commit that motivated it
arrived through a PR, which the hook does not see at all. It exists because the other checks are
blind to it: when a page loses most of its body but the surviving markup is
valid and the remaining links resolve, codespell and lychee both PASS. That is exactly what
happened in DOCS-6442: a retirement campaign meant to delete one `{% columns %}` content-ref
block from the Storage Engines landing page and deleted 23 of 24 instead (298 lines → 22,
24 content-refs → 1). `SUMMARY.md` was untouched, so the nav still listed all 27 engines while
the page listed one; a reader found it two days later.

Net loss is the metric, not raw deletions — raw deletions flag every reformatting campaign (alias
expansion, hard-break removal, changelog normalization), because those *rewrite* lines. Measured
over 300 commits of this repo: raw deletions >40% flags 17 files, net loss >40% flags 4.

A big shrink is often correct, so this gate is meant to be **acknowledged, not silenced** — in
the same checked-in register, after confirming the page still covers what it should:

```yaml
shrink:
  - path: tools/debian/README.md
    reason: "3 of 5 child pages retired — DOCS-5976"
```

`DOC_LINT_ALLOW_SHRINK='path/to/README.md'` still works for a one-off local run. Tunable:
`DOC_LINT_SHRINK_PCT`, `DOC_LINT_SHRINK_MIN`, `DOC_LINT_SHRINK_FLOOR`, `DOC_LINT_BASE`;
`DOC_LINT_ALLOW_SHRINK=all` disables the check locally.

One shape the guard cannot see: a page **moved and gutted in the same commit**. The pre-image is
under the old path, so the new path looks like a new file with nothing to have lost.
For a landing page, the fastest confirmation is to compare its content-ref count against the
space's `SUMMARY.md` children — `SUMMARY.md` is authoritative for nav, and it is what DOCS-6442
used to rebuild the page.

- A real term flagged as a typo? Add it to `.codespellignore` (one word per line) — sparingly.
- The lychee exclude set skips **any URL containing `{` or `%7B`** — which covers `{alias}`
  links (so they never trip link-check), but also means a genuinely broken link that happens to
  contain a brace would be skipped too. Don't rely on lychee to catch braced URLs; just don't
  hand-expand aliases.

> **CI failure notices.** When a workflow run fails on GitHub, the run summary may link to
> internal Atlassian SOP pages (`mariadbcorp.atlassian.net/...`) for fix steps. Those URLs
> require MariaDB SSO — they're not public and won't open from an external browser session.

> **Hook vs. PR scope.** The pre-commit hook and `/precommit` check only **staged** files; CI
> checks the **full PR diff**. Passing the hook is not a guarantee CI passes — run the
> whole-branch command above before opening the PR. (See `.claude/README.md`.)

## 1a. The acknowledgment register

`.claude/hooks/doc-lint-allow.yml` is where the two acknowledgeable guards — orphaned pages and
gutted pages — take "yes, on purpose". Two sections, because a page can legitimately be unlisted
without being gutted and vice versa, and every entry carries a reason and the ticket it traces to:

```yaml
orphan:
  - path: release-notes/enterprise-server/12.3/whats-new.md
    reason: "unreleased, hidden until beta ships — DOCS-6391"

shrink:
  - path: tools/debian/README.md
    reason: "3 of 5 child pages retired — DOCS-5976"
```

The `url-path:` section (DOCS-7069) works the same way, for a page whose published URL can't
match its file path because it's synced from another repo and has to be fixed there.

Four rules worth knowing before you add an entry:

- **It is strict YAML-subset, not YAML.** `.claude/hooks/allowlist.py` is the only parser, it is
  standard-library-only on purpose (these checks run from a pre-commit hook and from a runner
  that installs nothing), and it rejects anything outside the shape above with a **line number**.
  A wider dialect is a hard error rather than a half-understood acknowledgment — the failure mode
  it exists to prevent is an entry the reviewer can see in the diff and the gate cannot.
- **`all` is refused here.** The `DOC_LINT_ALLOW_*` variables take it for a one-off local run; in
  a checked-in file it would be a permanent repo-wide disable that reads like an acknowledgment.
- **A stale entry fails.** An `orphan:` entry whose page has since been listed in `SUMMARY.md`,
  or deleted, or which never named a page in any space, a `url-path:` entry whose page is gone,
  unlisted, or now matches its URL, and a `shrink:` entry whose page is gone:
  all of them turn the gate red, naming the line to delete. The register prunes itself at the
  point someone forgets rather than piling up entries nobody dares remove. There is no
  "un-shrink" signal, so a `shrink:` entry whose page has since regrown still needs a manual pass.
- **A malformed register is exit 2, never an empty one.** Reading it as empty would fail a PR
  that *had* acknowledged its finding correctly.

Check it on its own with `python3 .claude/hooks/allowlist.py validate`, and audit the orphan half
with `python3 .claude/hooks/navcheck.py stale` and the URL half with
`python3 .claude/hooks/urlcheck.py stale`.

Two more sections belong to the Post Download checks (`.claude/hooks/postdownload.py`):

- **`no-standalone:`** — a connector release with no Post Download page, ever, because that
  version shipped only inside a Server release.
- **`pending-postdownload:`** — a release whose Post Download page comes in the **next** PR. A
  release round lands in two steps, never one merge: GitBook resolves a cross-space link when its
  file syncs, so a Post Download page merged together with the release notes it links to keeps
  broken links until it is edited again (DOCS-6962). The release notes PR adds one entry per new
  release notes page, and the new-page gate passes without the platform page. Once those notes
  are live, hidden or published, the follow-up PR adds the Post Download pages and their
  `platform/SUMMARY.md` entries and deletes the entries.

```yaml
pending-postdownload:
  - path: release-notes/connectors/c/3.4/3.4.11.md
    reason: "Post Download page follows once these notes are live — DOCS-6962"
```

Both sections prune themselves: an entry whose release now has its Post Download page, or whose
page is gone, fails `postdownload.py audit`, and so does a page listed in both. That is what makes
the follow-up PR remove its entries. `python3 .claude/hooks/postdownload.py pending` lists the
pending entries with the date each one landed.

## 2. Structural sanity checks (heuristic)

These aren't enforced by CI but catch common GitBook mistakes. They're heuristics — **ignore
anything inside fenced code blocks (```) or `{% code %}` blocks**, since SQL/JSON/protocol
samples legitimately contain `{`, `%`, and raw URLs.

- **Frontmatter:** new pages have `description:` (and usually `icon:`).
- **`SUMMARY.md`:** if you added/moved/renamed a page, its `SUMMARY.md` entry exists, points at
  the right path, and matches the surrounding indentation/link style. (The nightly error-sync
  job legitimately auto-commits `server/SUMMARY.md` — that's an authorized exception.)
- **Retired/moved URLs → redirects:** if the PR renames, moves, or deletes published pages,
  produce a GitBook redirect CSV so old bookmarks don't dead-end (there's no in-repo redirect
  mechanism). See `dev-docs/cookbook-gitbook-redirects.md` or run `/redirects-csv`.
- **GitBook blocks:** hints use a valid style (`info`/`warning`/`danger`/`success`); `tabs`,
  `code`, `content-ref` blocks are balanced (every open has its `end…`).
- **Links:** same-space links are relative `.md` paths; cross-space links use `{alias}`.
- **Generated content:** you did **not** hand-edit `help-tables/` or server error-code pages —
  edit the source reference page instead.

## Automating it

- **`/precommit`** — runs the checks on **staged** files on demand.
- **`docs-check`** skill — runs them against your changed files and reports by check.
- **Pre-commit hook** (`.claude/hooks/pre-commit.sh`, wired in `.claude/settings.json`) — runs
  `doc-lint.sh` on staged files when **Claude Code** runs `git commit`, blocking on real
  failures and warning (without blocking) if a tool isn't installed. It does **not** gate human
  or GitBook-UI commits — see `.claude/README.md`.

## Changing the linter itself

Editing `doc-lint.sh` means editing the only gate for dead GitBook includes and for gutted
pages, so run its regression suite before you commit:

```bash
.claude/hooks/doc-lint-test.sh              # --keep to inspect the sandbox, --verbose for output
```

It builds its own fixtures in a throwaway git repo under `TMPDIR` and asserts both the exit code
and the message for every check above, including the "tool not installed" SKIP branches. CI runs
it on every PR on Linux **and** macOS (`.github/workflows/doc-lint-test.yml`) — the two-platform
matrix is not ceremony: both of the plumbing bugs found in this script so far were visible on
exactly one of the two (DOCS-6409 on Linux only, an empty-array expansion on macOS bash 3.2
only). Added in DOCS-6471.
