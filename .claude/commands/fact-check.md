---
description: Fact-check a docs section against MariaDB source — three Sonnet passes plus an Opus double-check per group of pages, written up as one findings report. Report-only; estimates the cost and asks before running.
argument-hint: <path> [<path> …] [DOCS-XXXX]
allowed-tools: Bash, Read, Grep, Glob, Write, Agent
---

# /fact-check

Run the **`fact-check`** skill in `.claude/skills/fact-check/SKILL.md` for `$ARGUMENTS`.

- Resolve the section path(s) and the optional DOCS key (else infer the key from the current
  branch; no key → a path slug).
- Read `reports_dir` + `sources` from `.claude/doc-sources.local.json`; check the needed source
  repos are configured (and the ColumnStore submodule is checked out, for `columnstore/`).
- Build the page list, drop the default exclusions, and print the page count, the cost
  estimate ($0.33–0.45 per page) and the time estimate. **Wait for a yes.**
- Settle version targeting, then run the groups (≤ 5 pages each): three lens passes on Sonnet,
  then one Opus double-check per group. Resumable from the run directory.
- Write `report.md` (sweep variant, `dev-docs/cookbook-fact-trail.md`) and regenerate
  `INDEX.md`. Report-only — never edits docs.

Section: $ARGUMENTS
