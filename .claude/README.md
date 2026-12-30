# `.claude/` — shared Claude Code configuration

This directory is **committed and shared** across everyone who works on the docs with Claude
Code. It contains:

| Path | What it is |
|------|------------|
| `settings.json` | Project settings, incl. the `PreToolUse(Bash)` hook wiring |
| `settings.local.json` | **Personal** overrides — gitignored, never committed |
| `hooks/doc-lint.sh` | Canonical codespell + lychee linter (single source of truth, mirrors CI), plus the checks it delegates to their own scripts: includes (`includecheck.sh`), Mermaid edge-label contrast (`mermaidcheck.py`), page descriptions (`desccheck.py`), heading anchors (`fragcheck.py`), orphaned pages (`navcheck.py`), published URLs (`urlcheck.py`) and gutted pages (`shrinkcheck.py`). All of them are gated in CI too |
| `hooks/includecheck.sh` | Resolves every relative GitBook `{% include %}`; fails on a dead or cross-space target. Also the entry point for `includecheck-pr.yml` (DOCS-6586), which runs it tree-wide |
| `hooks/crossspacecheck.py` | Fails a relative link (Markdown, reference definition, `href`, `src`, or content-ref `url`) that leaves its own space; those must be `{alias}` space links (DOCS-7156). Also fails a space link, alias or expanded, whose path ends in `.md` (DOCS-7195). History-aware. Called by `doc-lint.sh` and by `crossspacecheck-pr.yml` |
| `hooks/mermaidcheck.py` | Fails a Mermaid flowchart whose edge labels miss WCAG AA contrast in GitBook's dark theme (DOCS-6630); `--fix` adds the house fix. Called by `doc-lint.sh` and, tree-wide, by `mermaidcheck-pr.yml` |
| `hooks/desccheck.py` | Fails a frontmatter `description:` that GitBook renders broken — over 200 characters, split by a blank line, containing Markdown, or repeating the H1 (DOCS-6763). Called by `doc-lint.sh` and, on changed pages, by `desccheck-pr.yml` |
| `hooks/railroadcheck.py` | Fails a railroad-diagram SVG without the white background card that keeps its connector lines visible in GitBook's dark theme (DOCS-6637); `--fix` adds it, and is the last step of every regeneration (`dev-docs/railroad-diagrams.md`). Run tree-wide by `railroadcheck-pr.yml`. Not called by `doc-lint.sh`, which checks Markdown |
| `hooks/fragcheck.py` | GitBook-accurate heading-anchor checker, called by `doc-lint.sh` and by `fragcheck-pr.yml` |
| `hooks/timeless.py` | High-precision finder for undated product claims ("currently in beta", "coming soon", "at the time of writing"), the check behind the style guide's *Timeless wording* rule (DOCS-6640). **Advisory only** — called by `nightly-timeless.yml` and the `style-apply` skill, never by `doc-lint.sh` or a PR gate |
| `hooks/navcheck.py` | Orphaned-page (nav coverage) checker, called by `doc-lint.sh` and by `navcheck-pr.yml` |
| `hooks/urlcheck.py` | Fails a page newly published at a URL that doesn't match its file path, with the URL derived from `SUMMARY.md` the way GitBook does it (DOCS-7069). Reuses `navcheck.py`'s helpers; called by `doc-lint.sh` and by `urlcheck-pr.yml` |
| `hooks/shrinkcheck.py` | Net line-loss ("gutted page") guard, called by `doc-lint.sh` and by `shrinkcheck-pr.yml`. Was an inline block in `doc-lint.sh` until DOCS-6586 |
| `hooks/postdownload.py` | The Post Download page map, plus three checks: `audit` keeps the `no-standalone:` and `pending-postdownload:` registers true, `new <rev>` fails a release-notes page added since `<rev>` that lacks its `platform/post-download/` page or its `platform/SUMMARY.md` entry and isn't acknowledged by either register (DOCS-6408), and `pending` reports pending entries that have been on `main` for more than five days, so a follow-up Post Download PR can't be forgotten (DOCS-6962). Called by `doc-lint.sh`, by `postdownload-pr.yml`, and by `nightly-postdownload.yml`, which sweeps `main` for pages that landed without theirs (DOCS-6882) |
| `hooks/changelog-lines.py` | The revision list of a changelog page, read-only from `git log`: Server in `prep-changelog`'s format, connectors in a format inferred from the previous page, the two repo-setup scripts from their `# Notes:` block (plus the version and sha256), with `--verify` to regenerate a published page and diff it first. Used by the `prep-changelog` skill (DOCS-6612) |
| `hooks/rn-generate.py` | A draft Community Server release notes page, read-only from MariaDB Jira and `git log`: the field rules of the Apps Script `create_CS_RN_doc_v2()` applied per release, corrected against the release commits (`--no-correct` reproduces the script), with a TSV of review flags. The start of the planned release-notes skill (DOCS-7099) |
| `hooks/rn-generate-es.py` | The fix lists of an Enterprise Server release (Notable Changes and Issues Fixed for the release notes page, and the changelog's Issues Fixed), read-only from MariaDB Jira and `git log` in the MariaDBEnterprise clone: the Apps Script `create_ES_RN_doc_v2()` field rules for one release, corrected against the release commits, then Ralf Gebhardt's review rules (debug-only fixes changelog-only, Notable Changes only for interface changes, unshipped engines left out). Writes a review file of flags, backported features, and every ticket left out. The hand-written sections stay hand-written. Shares `rn-generate.py`'s Jira access and text rules (DOCS-7287) |
| `hooks/ci-page.py` | A series' Changes & Improvements page, read-only from MariaDB Jira and `git log`: `create` drafts it at the Preview from the `Preview_X.Y` label (cross-checked against the preview TODO's links with `--todo`), and `check` diffs it, and the RC or GA release notes copied from it, against Ralf Gebhardt's Preview and New Feature searches (DOCS-7110), corrected against the release commits as `rn-generate.py` does (DOCS-7116). Pass `--repo <server clone> --release-todo TODO-XXXX` so the revision is the TODO's release commit, not the X.Y branch; fetch the clone first, as the script never does. `--no-correct` is Jira only. Shares `rn-generate.py`'s Jira access and bullet text rules |
| `hooks/doc-lint-allow.yml` | The acknowledgment register: `orphan:` and `shrink:` entries, each with a reason, for the two guards that have legitimate exceptions. A checked-in file rather than an environment variable so the acknowledgment is a diff line the reviewer reads |
| `hooks/allowlist.py` | The **only** parser for that register — a strict subset of YAML, standard library only. Both guards read it through this one script |
| `hooks/pre-commit.sh` | PreToolUse hook: gates Claude-made `git commit`s by calling `doc-lint.sh` |
| `hooks/doc-lint-test.sh` | Regression suite for `doc-lint.sh` — fixtures in a throwaway repo; run it after editing the linter |
| `skills/` | Shared skills (e.g. `docs-check`) |
| `skills/pr-monitor/` | `/pr-monitor`: read-only report of open PRs by author group and status (needs attention, in flight, stale). `pr-monitor.py` does the work; asks for permission to run it once, on first use; tests in `test/` |
| `commands/` | Shared slash commands (e.g. `/precommit`) |

## First-time setup (new teammates)

The skills and commands need **no installation** — they're committed here, so cloning the repo
and opening it in Claude Code makes all of them available automatically (Claude Code auto-loads
`.claude/skills/`, `.claude/commands/`, and `CLAUDE.md` → `AGENTS.md`). Type `/` to see the
commands. What you *do* set up is the per-user, gitignored pieces below.

> Launching Claude from a **parent workspace folder** that contains this repo as a subdirectory
> (instead of opening `mariadb-docs/` directly)? Auto-loading won't reach the project skills.
> See [`dev-docs/cookbook-multi-repo-workspace.md`](../dev-docs/cookbook-multi-repo-workspace.md)
> for the user-global symlink setup that fixes it.

1. **Install Claude Code** and get access to the `mariadb-docs` repo. Clone it and open the repo
   folder in Claude Code.
2. **Approve the project hooks.** On first open, Claude Code asks you to trust this project's
   settings — the committed `PreToolUse` hook (see *Trust model* below). Approve it to enable the
   pre-commit doc check.
3. **Connect the MariaDB Jira** (needed for `/jira-*`, `/doc-ticket`, `/impact`, `/skill-bug`,
   `/propose-improvement`). You need **one** Atlassian MCP connection that reaches
   `mariadbcorp.atlassian.net`; the tooling doesn't care what it's called. Check what you already
   have:
   ```bash
   claude mcp list          # look for an Atlassian entry
   ```
   If the account-level **`claude.ai Atlassian MCP`** connection (v2, preferred) or the older
   **`claude.ai Atlassian Rovo`** connection is present and authenticated to your MariaDB account,
   you're done. Only if you need MariaDB *alongside* another Atlassian
   account (e.g. GridGain) in the same session, add a second, separately-authenticated server:
   ```bash
   claude mcp add --transport http atlassian-mariadb https://mcp.atlassian.com/v1/mcp
   ```
   then `/mcp` → `atlassian-mariadb` → authenticate **in a browser signed in to your MariaDB
   account**. Either way, verify with `getAccessibleAtlassianResources()` — it must list
   `mariadbcorp`. Full steps + the wrong-account pitfall:
   `dev-docs/cookbook-jira-workflow.md › Connecting the MariaDB Jira`.

   **The MariaDB Jira (MDEV, MENT, TODO) is separate** (`/prep-changelog`, `/triage-epic`,
   `/all-sources`, `rn-generate.py`, `rn-generate-es.py` and `ci-page.py` use it). On 21 Dec 2026 it moved from
   `jira.mariadb.org` (Jira Server) to Atlassian Cloud; scripts use **`https://mariadb.atlassian.net`**,
   and `jira.mariadb.org` links redirect to the new site (DOCS-7299). The Atlassian MCP connector
   holds one site at a time, so keep it on `mariadbcorp` and reach this Jira with an **API token**:
   create one at id.atlassian.com › *Security* › *API tokens* (**Create API token**, not "with
   scopes"; it expires within a year), copy it, and save it to a file only you can read:
   ```bash
   mkdir -p ~/.config/mariadb-jira && pbpaste > ~/.config/mariadb-jira/api-token && chmod 600 ~/.config/mariadb-jira/api-token
   ```
   **Type** that command: copying it from here replaces the token on your clipboard. The token
   file must start with `ATATT`. That path is the default; point `JIRA_API_TOKEN_FILE` at another
   file, or export `JIRA_API_TOKEN`. The email is `$JIRA_EMAIL`, else `git config user.email`.
   Check it with
   `curl -s -o /dev/null -w '%{http_code}\n' -u "$(git config user.email):$(cat ~/.config/mariadb-jira/api-token)" https://mariadb.atlassian.net/rest/api/2/myself`
   (expect 200). Release **TODO** tickets are not public, so anonymous requests can't see them.
4. **Configure local source repos** (for `/doc-ticket` and `/impact` verification). Clone the
   MariaDB source you work on (e.g. `MariaDB/server`); the **first run** of those commands prompts
   for the path + authoritative ref and saves `.claude/doc-sources.local.json` (gitignored).
   `/triage-epic` shares this config but does **not** require it — without a clone it still tiers
   and promotes tickets, only skipping the revert check (it says so in every brief). If you do
   clone for it, `git clone --filter=blob:none https://github.com/MariaDB/server.git` is plenty —
   just never `--single-branch`, which drops the `bb-*` and `preview-*` branches it reads.
5. **Install the local check tools** (for `/precommit`, `docs-check`, and the pre-commit hook):
   `pipx install codespell`, install [`lychee`](https://github.com/lycheeverse/lychee), and ensure
   `jq` is present. If they're missing, the checks just warn — **CI still gates** every PR.
   Optional: `gh` (GitHub CLI) for PR linking in `/jira-resolve`, and for `/triage-epic`'s
   supplementary GitHub lookups when you have no local clone. `/triage-epic` additionally needs
   `curl` and `jq` as hard requirements — it reads the MariaDB Jira REST API with the API token
   from step 3 (unrelated to the Atlassian MCP connection) and parses JSON; it preflights both,
   and the reachability of that host, before sweeping an epic.
6. **Read, then try.** Skim `CLAUDE.md` (golden rules + skill/command list) and `AGENTS.md` (repo
   map). Smoke-test with `/jira-mine` and `/precommit`.

> Only steps 3–5 are per-user. Everything else comes with the clone.

## ⚠️ Trust model — read before cloning

`settings.json` registers a **`PreToolUse(Bash)` hook**. Once you open this repo in Claude Code,
that hook runs `.claude/hooks/pre-commit.sh` (which runs `doc-lint.sh`) **on every Bash command
Claude executes** — automatically, with no per-run prompt.

Consequences:

- **Cloning + opening this repo = agreeing to run these committed shell scripts locally.**
- A pull request that edits `.claude/hooks/*.sh` is proposing **code that will execute on the
  machine of anyone who reviews that PR in Claude Code.** Review changes to these scripts with
  the same scrutiny as any executable — this repo accepts outside contributions.
- If you don't want the hook, override it in `.claude/settings.local.json` (gitignored) or
  disable hooks in your Claude Code settings.

## Scope — what the hook does and does NOT cover

The pre-commit hook **only gates commits that Claude Code makes via the Bash tool.** It does
**not** run for:

- a human running `git commit` in a terminal,
- IDE / GUI commits,
- edits made in the **GitBook web app** (which sync back as `GITBOOK-XXX` commits).

So it's a convenience that catches issues in agent-driven commits early — **not** a
team-wide guarantee. For coverage of *all* commits, install a real Git hook
(`core.hooksPath`) or adopt the [`pre-commit`](https://pre-commit.com) framework that calls
`doc-lint.sh`. **CI is the authoritative gate** for every PR regardless.

## Hook vs. CI: passing the hook ≠ passing CI

| | Files checked |
|--|--------------|
| Pre-commit hook / `/precommit` | **staged** files only (`git diff --cached`) |
| `docs-check` skill | changed vs `main` (staged + unstaged + `origin/main...HEAD`) |
| CI (`codespell.yml`, `link-check-pr.yml`) | the **full PR diff** against the base branch |

A file changed earlier in your branch but not currently staged can pass the hook yet still be
linted by CI. Before opening a PR, run the full check over your whole branch diff — see
`dev-docs/cookbook-pre-pr.md`.

## Who tests the linter

`hooks/doc-lint.sh` had no test of its own until DOCS-6471, and it cost a real outage: DOCS-6409
was a `mktemp` template with no `X` characters that made the script **exit 2 on every
GNU-coreutils run** — for 135 commits. Because the failing line sat *before* the checks, it
silently took the GitBook include resolver down with it, so a feature shipped the same day never
ran on Linux at all. On BSD/macOS `mktemp` the identical line worked fine, so the only machine
that could have noticed was a Linux one, and nothing on Linux ever ran the script.

`hooks/doc-lint-test.sh` is the gate for that class. It builds fixtures in a throwaway git repo
under `TMPDIR` — it never reads this checkout's content — and asserts exit codes and messages for
the include resolver, the gutted-page guard, the env-var knobs, the repo-root guard, and every
"tool not installed" SKIP branch. Since DOCS-6586 it also covers `includecheck.sh` as its own
entry point — its `--stdin0` mode, its usage errors, and the fact that a missing
`includecheck.sh` FAILS `doc-lint.sh` rather than SKIPping (every other dependency is an external
tool a contributor may not have; that one is checked in beside it, so its absence is a broken
checkout). DOCS-6586 also added the `navcheck.py` cases: both orphan directions, the
`DOC_LINT_ALLOW_ORPHAN` hatch, `check` vs `new`, what is not a page (`SUMMARY.md`, anything under
`.gitbook/`) and what is not a space (no `SUMMARY.md` beside it), the ignored-vs-untracked
enumeration distinction, and four SKIP branches.

DOCS-6586's second half added 27 more, for the acknowledgment register and the two guards that
now read it: what `allowlist.py` accepts and what it rejects, each rejection asserting the
line number as well as the exit code; that a register entry acknowledges an orphan or a shrink
through both entry points; that the register and the `DOC_LINT_ALLOW_*` variables are unioned
rather than exclusive; that a **stale** acknowledgment fails (the page has since been listed, or
deleted, or was never a page in any space) and that neither a narrow file scope nor a local
`DOC_LINT_ALLOW_*=all` can hide one; that a malformed register is exit 2 rather than being read
as an empty one; and that `shrinkcheck.py`'s own surface holds up — `--stdin0` against a path
containing a space, the counts line the CI assertion reads back, its usage errors, and its SKIP
branches. DOCS-6630 added 11 for `mermaidcheck.py`: the unfixed, fixed, low-contrast and
unlabelled cases, the one-line directive first proposed on that ticket (which must fail), the
detector regression its first draft shipped, `--fix` idempotence, `--stdin0`, and the
`doc-lint.sh` delegation. DOCS-6637 added 7 for `railroadcheck.py`: raw generator output, the
`fill=` attribute that the generator's CSS overrides, a card that misses 3:1, `--fix` padding
and idempotence, and `--stdin0`. DOCS-6763 added 11 for `desccheck.py`: the 200/201-character
boundary, a blank line in a folded scalar, a backtick, a title repeat, the `<`/`&` case that must
pass, the `agent-skills/` exemption, `--stdin0` with a space and with empty input, its usage
error, and the `doc-lint.sh` delegation. Run the suite after any change to `doc-lint.sh`,
`includecheck.sh`, `mermaidcheck.py`, `desccheck.py`, `railroadcheck.py`, `navcheck.py`, `shrinkcheck.py` or
`allowlist.py`:

```bash
.claude/hooks/doc-lint-test.sh              # --keep to inspect the sandbox, --verbose for output
```

`.github/workflows/doc-lint-test.yml` runs it on **every** PR, on both `ubuntu-latest` and
`macos-latest`, and shellchecks every tracked shell script alongside it. Both platforms on
purpose: the suite's first run found the mirror image of DOCS-6409 — an empty-array expansion
that is an error under `set -u` before bash 4.4, so on the bash 3.2 that stock macOS still ships,
every `{% include %}` climbing out of its own directory was misreported as unresolvable. Same
class of bug, opposite platform. A single-runner gate sees one and not the other.

## Single source of truth

The codespell flags and the lychee exclude set are defined **only** in `hooks/doc-lint.sh`.
The skill, the `/precommit` command, and `dev-docs/cookbook-pre-pr.md` all delegate to it. If CI
changes those flags/excludes, update `doc-lint.sh` and nothing else.
