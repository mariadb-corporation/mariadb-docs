# Cookbook: MariaDB DOCS Jira workflow

Conventions reference for the `jira` skill, the `/jira-*` commands, and `doc-from-ticket`.
The skill (`.claude/skills/jira/SKILL.md`) is the source of truth for the exact tool payloads;
this page is the human-facing overview.

## The DOCS project (ground truth, verified 2026-12-11)

| | |
|--|--|
| Site | `mariadbcorp.atlassian.net` (cloudId `164b0d33-ee39-4b4d-b1d5-e71a97376560`) |
| Project | `DOCS` — "Documentation", id `10037`, **team-managed** |
| Board | [DOCS board](https://mariadbcorp.atlassian.net/jira/software/projects/DOCS/boards/30) (id 30). Kanban, no backlog: **no sprints** |
| Issue types | **Task** (default), **Bug**, Epic, Subtask — no Improvement |
| Create requires | only **Summary** (priority defaults to Major) |
| Components / fix versions | not used |

**Bug vs Task.** File a **Bug** for a defect in published documentation: something wrong,
broken, or missing that a reader would hit. Everything else (new content, restructuring,
clarification, tooling) is a **Task**.

### Workflow

```
TODO ──▶ Confirmed ──▶ IN PROGRESS ──▶ Review ──▶ Closed
                           │                          ▲
                           └── On Hold / Needs Feedback / CANCELED / DUPLICATED
```

New tickets start in `TODO`. Triage moves a ticket to **`Confirmed`** once it is functionally
triaged and a writer can start on it; `/jira-start` expects that state and asks before starting
anything still in `TODO`.

Board columns: BACKLOG (`TODO`), ON HOLD, CONFIRMED, NEEDS FEEDBACK, IN PROGRESS, IN REVIEW,
CLOSED. The board has no separate backlog.

All transitions are **global** (available from any status) and have **no required screen**.
Transition by **name** (ids are stable hints): Confirmed=9, IN PROGRESS=21, Review=2, Closed=31,
On Hold=6, Needs Feedback=5, TODO=11, CANCELED=3, DUPLICATED=4.

## Connecting the MariaDB Jira

DOCS lives in MariaDB's Atlassian (`mariadbcorp.atlassian.net`). What the tooling needs is **one
Atlassian MCP connection that reaches that site** — it does not care what the connection is called.

There are three ways to have one. All of them talk to `mcp.atlassian.com`:

| Connection | How you get it | Generation | Tool prefix |
|------------|----------------|------------|-------------|
| `claude.ai Atlassian MCP` | the account-level Atlassian connector from the claude.ai connector directory | **v2 (preferred)** | `mcp__claude_ai_Atlassian_MCP__*` |
| `claude.ai Atlassian Rovo` | the older account-level Atlassian integration on claude.ai | v1 | `mcp__claude_ai_Atlassian_Rovo__*` |
| `atlassian-mariadb` | `claude mcp add --transport http atlassian-mariadb https://mcp.atlassian.com/v1/mcp` | v1 | `mcp__atlassian-mariadb__*` |

**Use v2 when you have it.** It covers everything the `jira` skill does, reaches more Atlassian
products, and takes simple HTML for @mentions in comments instead of hand-built ADF. After
connecting it on claude.ai, authenticate it in Claude Code with `/mcp` → `claude.ai Atlassian MCP`.
Several v2 tools have different names from their v1 equivalents; the `jira` skill carries the
mapping table. The v1 connections keep working as fallbacks: the skill tries v2 first, then each
v1 connection, and uses the first one that reaches `mariadbcorp`. So if your v2 is signed in to
another account (e.g. GridGain) and `atlassian-mariadb` reaches MariaDB, the commands use
`atlassian-mariadb`.

**If your account-level connection already reaches `mariadbcorp`, you are done — you do not need
to add a second server.** Add `atlassian-mariadb` only when you need MariaDB *alongside* another
Atlassian account (e.g. GridGain) in the same session: authenticate it in a browser signed in to
`mariadbcorp.atlassian.net` (incognito or a separate profile if your default session is the other
account), via `/mcp` → `atlassian-mariadb` → authenticate.

Either way, **verify before trusting it**:

```
getAccessibleAtlassianResources()
```

It must list `mariadbcorp.atlassian.net` (cloudId `164b0d33-…`) with Jira write access: a
`write:jira-work` scope on v1, or a `jira` product with `access: "read-write"` on v2.

> **The connection's name proves nothing about which account it reaches.** Only this call does.
> If it returns some other site (e.g. only `ggsystems`), that connection bound to the wrong
> account — log out of it in `/mcp` and re-authenticate under a MariaDB browser session. The
> `jira` skill runs this check before every operation.

## The end-to-end flow

```
/impact DOCS-XXXX          # (triage) analyze the change: docs needed? which pages? claims to verify
/jira-start DOCS-XXXX      # branch DOCS-XXXX-slug from main, ticket → IN PROGRESS
/doc-ticket DOCS-XXXX      # verify against MariaDB source, draft the .md edit
<review & commit, open PR> # your call — the skills never push/commit/PR for you
/jira-resolve DOCS-XXXX    # comment PR link, ticket → Review (editorial review)
/jira-close DOCS-XXXX      # after merge, ticket → Closed; closes the GitHub issue it came from
```

`/impact` is optional triage (the "explain" step) — run it first to decide *whether* and *what*
to document; it can also analyze an `MDEV-XXXXX` or a `MariaDB/server` PR before a DOCS ticket
exists. Supporting commands: `/jira-create <desc>` (file a new ticket),
`/jira-comment DOCS-XXXX <text>`, `/jira-mine` (your open tickets).

## Branch & PR conventions

- Branch name: **`DOCS-XXXX-short-slug`**, cut from latest `origin/main` with `--no-track`.
- First push: `git push -u origin DOCS-XXXX-short-slug`.
- Work lands via **PR** (so codespell / lychee / alias-expansion CI runs). Keep `DOCS-XXXX` in
  the branch name and commit messages.
- The skills **never** commit, push, or open the PR — those stay user-driven.
- If the ticket renames, moves, or retires published pages, also produce a GitBook redirect CSV
  (`dev-docs/cookbook-gitbook-redirects.md` or `/redirects-csv`) — old URLs dead-end otherwise.

## `doc-from-ticket` and source verification

DOCS tickets (esp. `[Auto] Documentation needed`) reference an upstream **MDEV** ticket
(`jira.mariadb.org`), a **Release Series**, and often a `github.com/MariaDB/server` PR.
`doc-from-ticket` follows that trail and **verifies every factual claim against local MariaDB
source** before drafting — because ticket prose is often a paraphrase or a feature *request*, not
shipped behavior.

- Source repos are configured per-user in `.claude/doc-sources.local.json` (gitignored; paths
  differ per machine). First run prompts for products + paths + the authoritative ref.
- Verification reads the configured **default ref** read-only via `git -C <path> grep/show <ref>`
  — it never checks out or modifies the source repo.
- Unverifiable claims are flagged for human confirmation, never asserted as fact.
