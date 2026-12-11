---
name: fact-check
description: Fact-check a section of mariadb-docs against MariaDB source code — every checkable claim on every page, three independent Sonnet passes plus an Opus double-check, written up as one findings report. Use when asked to "fact-check <section>", "run the fact-check on <path>", "check these pages against source", or for a section ticket of the corpus-wide fact-check. Report-only — never edits docs. Estimates cost and asks before running.
allowed-tools: Bash, Read, Grep, Glob, Write, Agent
owners: [shinz]
last_verified: 2026-11-30
status: active
---

# fact-check

Check a **section** of the docs (a folder, or a list of pages) against the product source code
and produce a **findings report**: the errors confirmed, the omissions found, and the false
alarms rejected. This is the method from the June 2026 pilot and the 2026-11-30 calibration
run (DOCS-7190), packaged so every writer runs it the same way.

It is **report-only**. It never edits a page. The writer reviews the report and fixes the
confirmed errors in normal PRs under the section's DOCS ticket.

For a single ticket's claims use `/doc-ticket` (drafting) or `/verify-claims` (re-audit). This
skill is for **sweeping many pages** that no ticket points at.

## Why it works this way (calibration, 2026-11-30, 20 pages)

- **Three lenses, not one.** 10 of 16 confirmed errors were found by only **one** of the three
  passes. A single pass misses about half. Never drop a lens to save money.
- **An Opus double-check.** It rejected 26% of flags as false alarms (June: 32%). Without it,
  about a quarter of reported "errors" are wrong.
- **Cost:** $0.33 per page measured (five pages per agent). Budget **$0.33–0.45 per page**.
- **Yield:** 0.8 confirmed errors per page on average; reference pages yield the most.

## 0. Config

Read `.claude/doc-sources.local.json` (gitignored) for **`reports_dir`** and **`sources`**,
exactly as `doc-from-ticket` §0 and `dev-docs/cookbook-fact-trail.md` › *Where reports live*
describe; prompt and validate if missing. Source repos are **read-only**
(`git -C <path> log/show/grep`, never `checkout`).

Which source backs which section:

| Docs path | Source (product in `sources`) |
|---|---|
| `server/**` | `server` (CS tree; full history with `mariadb-X.Y.Z` tags) |
| ES-only features (Enterprise-only pages, hints) | `enterprise-server` if configured; else mark ES-only claims unverifiable |
| `columnstore/**` | `server` submodule `storage/columnstore/columnstore` — check it is checked out (see below) |
| `galera-cluster/**` | `server` (`sql/wsrep*`, `scripts/wsrep_sst_*`); the Galera library itself is **not** available → claims about it are unverifiable |
| `maxscale/**` | `maxscale` (**private**) |
| `tools/enterprise/mariadb-enterprise-operator/**` | `enterprise-operator` (**private**) |
| `tools/community/mariadb-shell/**`, `mariadb-rest-service/**`, AI plugins | `mariadb-shell`, `ai-plugins` — but fixes go **upstream**, not in this repo (root `CLAUDE.md`) |

ColumnStore check (the submodule is often not initialized):

```bash
git -C "$server_path" submodule status storage/columnstore/columnstore
# leading "-" = not checked out → ask the user before running:
#   git -C "$server_path" submodule update --init storage/columnstore/columnstore
```

A section whose source isn't configured → stop and say which repo is missing. Don't run a
check that can only come back "unverifiable".

## 1. Scope and page list

Input: one or more paths (a folder or `.md` files) and optionally a DOCS key (the section
ticket). Build the list from git, sorted, so groups keep related pages together:

```bash
git ls-files -- '<path>/*.md' '<path>.md' | grep -v -e '/SUMMARY.md$' -e '/.gitbook/' | sort
```

**Excluded by default** (print what was dropped, with counts; include only if the user says so):

| Excluded | Why |
|---|---|
| `release-notes/**` | Historical record |
| `server/reference/error-codes/**` | Checked by script against `sql/share/errmsg-utf8.txt`, no AI |
| `platform/post-download/**` | Generated download pages |
| `maxscale/maxscale-old-versions/**` | Archived versions |
| `gridgain-*/**`, `mariadb-cloud/**` | No source available |

**Never run on the whole repository.** One section per run; the corpus-wide split lives in the
section tickets. More than ~1,000 pages → suggest splitting into several runs.

## 2. Estimate and confirm (always)

Before any agent starts, print and ask:

```
fact-check — <section> (<DOCS key or "no ticket">)
Pages: 182 (excluded: 12 error-code pages)
Groups: 37 of up to 5 pages → 111 checking passes (Sonnet) + 37 double-checks (Opus)
Estimated cost: $60–82 (at $0.33–0.45/page)
Estimated time: ~2–3 min per wave of 4 groups → ~25 min
Proceed?
```

Remind the writer that this counts against their monthly Claude spend limit. Wait for a yes.

## 3. Run directory (resumable)

```
<reports_dir>/<space>/<KEY or section-slug>/
  report.md                    # the findings report (step 6)
  runs/fc-<YYYY-MM-DD>/
    groups.txt                 # G1: path path path …  (one line per group)
    target.md                  # version targeting notes (step 4)
    G1-general.json  G1-structure.json  G1-detail.json  G1-skeptic.json
    …
```

`<space>` = first path segment (`server`, `maxscale`, …). No DOCS key → a slug of the path
(`server-reference-sql-functions`). **Resume:** on a re-run with the same run directory, skip
every group whose `-skeptic.json` exists, and re-run only the lens files that are missing.
`python3 -I .claude/skills/fact-check/scripts/fc_report.py status "<run dir>"` lists what is left.

Groups: consecutive pages from the sorted list, **at most 5 per group**, never crossing a
top-level subfolder if avoidable (shared source context makes the passes cheaper).

## 4. Version targeting (before fan-out)

Wrong version assumptions were the biggest source of false "fixes" in earlier campaigns.
Before launching agents, settle and write to `target.md`:

- **Server:** docs cover the maintained series (10.6 onward). Record `cat VERSION` of the
  server tree and its HEAD SHA. Something removed in the current tree may still be correct for
  10.6–11.x readers; a page about one historical release ("added in 10.2") is judged on names
  and versions, not on later removals.
- **MaxScale:** the version each page documents (folder, version notes) and the matching tag
  or branch in the source. A parameter added after the documented version is not a docs error.
- **ColumnStore:** the version the docs target vs. the submodule's `git describe`.
- **Connectors / tools:** which release line(s) the page covers. Docs often describe a newer
  line than the branch checked out by default, or two lines at once (the 2026 connector
  campaign hit this on Connector/C++, Python and J); verify against each line the page covers.

Pass the relevant lines of `target.md` into every agent prompt.

## 5. Fan-out

Run **waves of up to 4 groups** (12 checking agents in flight). For each group, launch the three
lens agents in parallel with the Agent tool, `model: "sonnet"`, `run_in_background: true`. When
all three lens files of a group exist, launch that group's double-check with `model: "opus"`.
Keep the next wave starting as earlier groups finish. Report progress in one line per wave
(`Wave 3/10: G9–G12 checked, 21 flags, 6 confirmed so far`).

### Checking pass (one per lens) — prompt template

> You are one VERIFY pass in a documentation fact-check. Check MariaDB documentation pages
> against source code and report discrepancies. Read-only on every repo; write only your output
> file.
>
> Pages (relative to `<docs repo>`): `<the group's paths>`.
> Sources (read/grep only): `<path(s) from §0 with one line each on what lives where>`.
> Version targeting: `<lines from target.md>`. Version-introduction claims need git history
> (`git log -S'<symbol>' --reverse --format=%h -1`, then `git describe --contains <sha>`), not
> just the current snapshot; avoid slow `git tag --contains`.
>
> LENS: `<one of the three below>`
>
> Write JSON to `<run dir>/G<n>-<lens>.json`:
> `{"group":"G<n>","lens":"<lens>","source_sha":"<HEAD SHA you checked>","pages":[{"page":"<path>","claims_checked":N,"discrepancies":[{"id":"G<n>-<lens>-1","quote":"<exact doc text>","problem":"<what's wrong>","evidence":"<file:line @ sha, or commit>","severity":"high|medium|low"}]}]}`
> List only contradicted or outdated items, never "unverifiable". Final reply: one line per page
> with claims_checked and discrepancy count. Nothing else.

The three lenses (use these words; they are what the calibration measured):

- **general** — extract every checkable technical claim on each page (syntax, defaults, ranges,
  privileges, behavior, version markers, error codes, examples' expected output) and judge each
  against source: confirmed / contradicted / outdated / unverifiable. Be decisive; cite evidence.
- **structure** — syntax blocks and BNF (compare with the parser grammar, e.g.
  `sql/sql_yacc.yy`: clause order, optional parts, placeholders vs. keywords), configuration
  blocks and commands (do the parameters exist, are they spelled right, are values valid), code
  examples (do they work as shown, consistent identifiers, output matching what the code would
  produce), lists and tables vs. the source definitions, and internal consistency of each page.
- **detail** — exact values: defaults, min/max ranges, data types and lengths, return types,
  NULL handling, units, error codes and messages (`sql/share/errmsg-utf8.txt`), required
  privileges, version markers (added / removed / deprecated in), variable, option, status and
  column names and scopes, file paths and package names.

### Double-check (one per group) — prompt template

First merge the group's three lens files into `G<n>-flags.json`:
`python3 -I .claude/skills/fact-check/scripts/fc_report.py merge "<run dir>" G<n>`.

> You are the SKEPTIC pass in a documentation fact-check. Three independent passes flagged
> possible errors. Your job is the opposite of theirs: try to prove each flag WRONG (the docs
> are right, or the flag is not a real error). A flag stands only if you cannot defend the docs.
> Read-only on every repo; write only your output file.
>
> Input: `<run dir>/G<n>-flags.json`. Pages relative to `<docs repo>`. Sources: `<as above>`.
> Version targeting: `<lines from target.md>` — judge each flag against what the page claims for
> which version.
>
> 1. Deduplicate: merge flags describing the same problem (list the merged ids).
> 2. For each unique finding, re-read the page and the source yourself. Verdict: CONFIRMED (a
>    real error a writer should fix), REJECTED (docs defensible, flag wrong, or unproven — say
>    why), or OMISSION (docs not wrong, just incomplete).
> 3. Record which lenses found each item.
>
> Write JSON to `<run dir>/G<n>-skeptic.json`:
> `[{"page":"…","merged_ids":[…],"lenses":[…],"quote":"<doc text>","summary":"<one line>","verdict":"CONFIRMED|REJECTED|OMISSION","evidence":"<file:line @ sha>","reason":"<one or two lines>"}]`
> Final reply: counts (raw flags, unique, confirmed, rejected, omission), then one line per
> CONFIRMED item. Nothing else.

**Never** judge a flag yourself in place of the double-check, and never skip it for a group,
even one with zero flags from all three lenses (then write `[]` for that group yourself — no
agent needed).

## 6. The report

Build `<reports_dir>/<space>/<KEY or slug>/report.md` — the **sweep variant** of the
fact-trail report (`dev-docs/cookbook-fact-trail.md` › *Sweep reports*) — with the helper, so
every writer's report has the same shape:

```bash
python3 -I .claude/skills/fact-check/scripts/fc_report.py report "<run dir>" \
  --section <path> --key DOCS-XXXX --sources "server @ <sha> (VERSION 13.3.0)"
```

It refuses to run while any group lacks its double-check. The result looks like this:

```markdown
# Fact-check report — DOCS-XXXX (server/reference/sql-functions)

| Field | Value |
|-------|-------|
| DOCS ticket | DOCS-XXXX |
| Section | server/reference/sql-functions (373 pages, 75 groups) |
| Source | server @ <sha> (VERSION 13.0.1); <other products @ sha> |
| Generated | 2026-12-03 by fact-check |
| Status | checked |
| Result | 290 confirmed · 61 omissions · 104 rejected · 3,980 claims checked |

## Confirmed errors

| # | Page | Doc text | Problem | Source evidence | Lenses |
|---|------|----------|---------|-----------------|--------|
| 1 | sha2.md | "only works with TLS support" | No SSL guard on SHA2 since 10.6.0 | server sql/item_strfunc.cc:… @ <sha> | general, detail |

## Omissions
(same columns)

## Rejected flags
| Page | Flag | Why rejected |

## Pages checked
| Page | Claims checked (max of the three lenses) | Confirmed |
```

Then regenerate `INDEX.md` as the cookbook describes. Print a short summary in chat: counts,
the five most severe confirmed errors, the report path, and the actual agent count.

## 7. After the report

The writer fixes confirmed errors in ordinary PRs under the section's DOCS ticket (several PRs
are fine; batch by subfolder). Omissions are optional. Re-run `/fact-check` on a fixed
subfolder only if many pages changed.

## Guardrails

- **Report-only.** Never edit pages, never stage, commit or push, never file tickets
  automatically. The only files written are under the run directory and `report.md`/`INDEX.md`.
- **Confirm the cost first**, every run, even when resuming.
- **All three lenses and the double-check, always.** No single-pass shortcut.
- **Private sources stay private.** MaxScale, Enterprise Server and Enterprise Operator paths,
  code and unreleased details may appear in the local report and in the internal DOCS Jira
  ticket, **never** in PR titles, PR descriptions, commit messages, or any public comment.
  In a PR, describe the fix and cite public docs or release notes.
- **Unverifiable is not wrong.** Claims that need a running server or a source we don't have
  are left alone, not "fixed".
- **One section per run;** never the whole repository.
