# CLAUDE.md

Guidance for Claude Code (and other AI agents) working in the **MariaDB documentation** repository.

@import AGENTS.md

## Golden rules

1. **This repo is GitBook-backed and edited from two sides.** Pages are edited both in the GitBook web app (which syncs back as `GITBOOK-XXX` commits) and via Git pull requests (`DOCS-XXXX`). Treat `SUMMARY.md` files as GitBook-owned navigation — change them deliberately, never reorder casually. See `AGENTS.md` › *GitBook sync*.
2. **Source is Markdown + GitBook blocks.** Use `{% hint %}`, `{% tabs %}`, `{% code %}`, and `content-ref` correctly — not plain-Markdown substitutes. Reference: `dev-docs/gitbook-syntax.md`.
3. **Cross-space links use `{alias}/path`,** never raw `app.gitbook.com` URLs. A CI Action expands them. Do **not** expand or "fix" aliases yourself, and don't try to validate them locally. Reference: `dev-docs/link-aliases.md`.
4. **Every page needs frontmatter** with at least `description:` (and usually `icon:`). New pages must include it.
5. **American English**, Google developer-style tone. Local summary: `dev-docs/style-guide.md` (canonical guide is linked there).
6. **Run `docs-check` (or `/precommit`) before you commit.** It mirrors the CI gates (codespell + lychee link-check) so PRs pass on the first push. A pre-commit hook runs the same checks automatically — but **only on commits Claude makes via the Bash tool, and only on staged files**; human/IDE/GitBook-UI commits bypass it, and CI is the authoritative gate. Trust model and the hook-vs-CI scope caveat: `.claude/README.md`.
7. **Source-verified edits leave a fact-check paper trail.** Every `doc-impact` / `doc-from-ticket` / `bulk-campaign` / `fact-check` run writes a Markdown **fact-check report** (claim → doc `file:line` → source `file:line @ SHA` → verdict) to a per-user directory **outside the repo** (`reports_dir` in `.claude/doc-sources.local.json`) — **never committed**. `/jira-resolve` posts it to the DOCS ticket as a comment; `/verify-claims` re-audits it in any later session. One format, defined once: `dev-docs/cookbook-fact-trail.md`.

## Where things are

| Need | Go to |
|------|-------|
| Repo map, the documentation spaces, conventions, commands | `AGENTS.md` |
| What lives in which space + `SUMMARY.md` rules | `dev-docs/space-map.md` |
| GitBook block syntax (hint/tabs/code/content-ref) | `dev-docs/gitbook-syntax.md` |
| Railroad diagrams (generate, dark-mode card) | `dev-docs/railroad-diagrams.md` |
| Cross-space link aliases | `dev-docs/link-aliases.md` |
| Style summary | `dev-docs/style-guide.md` |
| Pre-PR checklist (mirror CI locally) | `dev-docs/cookbook-pre-pr.md` |
| DOCS Jira workflow (project facts, transitions, branch model) | `dev-docs/cookbook-jira-workflow.md` |
| Fact-check paper trail (report format, where it lives, lifecycle) | `dev-docs/cookbook-fact-trail.md` |
| GitBook redirects (CSV format for retired/moved URLs) | `dev-docs/cookbook-gitbook-redirects.md` |
| Publishing the docs-site MCP server to the official registry | `dev-docs/cookbook-mcp-registry.md` |
| Docs duty: #docs-notifications, bot and outside PRs, monthly link audit | `dev-docs/runbook-docs-duty.md` |
| Reviewing GitBook-UI edits (the nightly digest) | `dev-docs/cookbook-gitbook-edit-review.md` |
| Community Tools docs synced from product repos (AI Plugins, Shell) | `dev-docs/cookbook-community-tools-sync.md` |
| The generated MaxScale settings reference (never hand-edit it) | `dev-docs/cookbook-maxscale-settings-reference.md` |
| Claude Code status line (Roel's script) | `dev-docs/cookbook-statusline.md` |

## Skills

- **`docs-check`** — validate changed pages the way CI does (spelling, links, frontmatter, alias syntax, `SUMMARY.md` consistency) before committing or opening a PR.
- **`new-page`** — scaffold a new page (frontmatter, style, GitBook syntax, `SUMMARY.md` nav entry) in the right space.
- **`gitbook-format`** — emit/repair GitBook blocks (`hint`/`tabs`/`code`/`content-ref`/`include`) and fix link/alias form.
- **`style-apply`** — editorial pass: fix mechanical style violations (product naming, American spelling, banned words, heading case) and surface voice/structure issues for your call.
- **`jira`** — MariaDB DOCS Jira workflow; backs the `/jira-start`, `/jira-create`, `/jira-resolve`, `/jira-close`, `/jira-comment`, `/jira-mine`, `/jira-chase` commands. Needs an Atlassian MCP connection authenticated to MariaDB (see the Jira cookbook); `/jira-chase` also needs the Slack MCP.
- **`triage-epic`** (`/triage-epic DOCS-XXXX`) — sweep a release Epic's **On Hold** children, check each one's upstream MDEV (public `jira.mariadb.org` status + merged, non-reverted commits in local source), then post an evidence-backed triage brief and move the ticket On Hold → TODO. Dry-run by default; writes no docs — hand off to `/impact`.
- **`doc-impact`** (`/impact <MDEV|DOCS|PR>`) — the "explain"/triage step: analyze a source change for doc impact (user-facing? which pages? claims to verify?) and report — no edits. Writes the **fact-check report skeleton**. Feeds `/doc-ticket`.
- **`doc-from-ticket`** (`/doc-ticket DOCS-XXXX`) — turn a DOCS ticket into a **source-verified** doc edit (verifies claims against local MariaDB source; first run configures the source repos). Writes the completed **fact-check report** (`dev-docs/cookbook-fact-trail.md`).
- **`verify-claims`** (`/verify-claims DOCS-XXXX`) — re-audit a fact-check report in a later session: re-prove each claim against source at the recorded SHA and the current ref, flag drift. Read-only.
- **`all-sources`** (say **"all sources"**, or `/all-sources <question or DOCS-XXXX>`) — before asking an engineer, search every source for the answer: related Jira tickets (DOCS, MDEV, MCDEV, GridGain GG), Slack channels and threads, source repos and GitHub history (tags, commits, pull requests, tests), Confluence, Google Docs, our docs and the live site. Reports each hit with a quote, date and weight, flags contradictions, and drafts (never sends) one closed yes/no question if nothing answers it. Read-only.
- **`fact-check`** (`/fact-check <path> [DOCS-XXXX]`) — fact-check a whole docs section against source: three Sonnet checking passes plus an Opus double-check per group of pages, written up as one findings report (sweep variant of the fact-trail report). Report-only; estimates the cost and asks before running.
- **`bulk-campaign`** — drive a batched, verified, resumable multi-file pass across one space (e.g. a railroad-diagram campaign or a terminology rename), tied to a DOCS ticket; keeps one campaign fact-check report.
- **`propose-improvement`** (`/propose-improvement <topic>`) — file an agent-tooling proposal (new skill or broader change) as a DOCS Task + write the interviewed proposal MD.
- **`report-skill-bug`** (`/skill-bug <name>`) — file a DOCS Task (label `claude-skill-bug`) when a skill breaks.
- **`prep-changelog`** (`/prep-changelog DOCS-XXXX`) — build a release's changelog page for Community Server, any of the seven connectors, Enterprise Server (scaffold-and-paste), or a new `mariadb_repo_setup` / `mariadb_es_repo_setup` version (entries from the script's Notes block, plus its sha256 Versions row). Derives the range from the TODO ticket and tags, proves the format against the previous page with `changelog-lines.py --verify`, then generates the revision list read-only. Never runs the `prep-changelog` script.
- **`gitbook-review`** (`/gitbook-review [today | <sha> | <digest permalink>]`) — review GitBook-UI edits from the nightly digest: sort GitBook's own reformatting from real content changes, check the content, and propose a fix-forward or a single-page revert per change. Asks before any PR, merge or Slack post; never reverts a whole commit or a synced Community Tools page. Reference: `dev-docs/cookbook-gitbook-edit-review.md`.
- **`gitbook-redirects`** (`/redirects-csv`) — build a GitBook redirect CSV when pages are renamed/moved/retired (header `source,destination`; destination must be a full URL). Reference: `dev-docs/cookbook-gitbook-redirects.md`.

## Agent-tooling layout

| Kind | Location |
|------|----------|
| Shared Claude Code config / skills / subagents | `.claude/` (committed) |
| Personal, machine-specific overrides | `.claude/settings.local.json` (gitignored) |
| Agent / contributor playbooks | `dev-docs/` |

> Note: `tools/` at the repo root is a **documentation space** (MariaDB Tools docs: Enterprise and Community tools), *not* a scripts directory. Agent scripts live under `.claude/hooks/`.
