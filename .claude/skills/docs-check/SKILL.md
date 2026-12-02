---
name: docs-check
description: Validate changed MariaDB documentation pages the way CI does, before committing or opening a PR. Use when the user asks to check docs, validate a page, run pre-PR checks, "check links", "run codespell", or before creating a docs PR. Runs codespell + lychee link-check on changed files and checks frontmatter, GitBook block balance, alias usage, and SUMMARY.md consistency, then reports pass/fail by check.
allowed-tools: Bash, Read, Grep, Glob
owners: [igusev]
last_verified: 2026-06-12
status: active
---

# docs-check

Mirrors the PR CI gates (codespell + lychee) locally and adds quick structural checks, so a
docs PR passes on the first push. Reference: `dev-docs/cookbook-pre-pr.md`.

## When to use

- Before committing doc changes or opening a PR.
- The user says: "check the docs", "validate this page", "run pre-PR checks", "check links",
  "run codespell", "will this pass CI?".

## Scope — which files

Default to the files the user changed. Determine the set in this order:

1. If the user named specific files/paths, use those.
2. Else use staged + unstaged changes vs `main`:
   ```bash
   git diff --name-only origin/main...HEAD -- '*.md' '*.html'; \
   git diff --name-only -- '*.md' '*.html'; \
   git diff --cached --name-only -- '*.md' '*.html'
   ```
   (de-duplicate the union; ignore deleted files).
3. If nothing changed, ask the user which space/path to check — **never** run across the whole
   repo unprompted (server alone is ~4,500 files).

## Checks

Run all that apply, then report each as PASS / FAIL / SKIPPED.

### 1–5. Spelling + links + includes + orphans + gutted pages — via `doc-lint.sh`

Run the **canonical** linter (the single source of truth for the CI-mirroring flags/excludes)
on the file set, from the repo root:

```bash
.claude/hooks/doc-lint.sh <files>
```

- It runs codespell and lychee with the exact CI-mirroring flags/excludes (defined only in
  `doc-lint.sh`) and exits non-zero on a real failure.
- If a tool isn't installed it prints a `SKIPPED` notice on stderr and does **not** fail —
  report that check as SKIPPED (`pipx install codespell`;
  lychee → https://github.com/lycheeverse/lychee).
- **Do not** re-spell the codespell flags or lychee excludes here — they live only in
  `doc-lint.sh`. If a codespell hit is a real term (not a typo), tell the user it can be added
  to `.codespellignore`; don't reword silently. Never report `{alias}` links as broken or
  expand them.
- It also resolves every relative `{% include %}` and fails on a **missing target** or one that
  **crosses a space boundary** (each top-level directory is a separate GitBook space, so a
  relative include may not leave it — cross-space reuse must use the by-ID form). It needs no
  external tool, so it never reports SKIPPED. It matters
  because a dead include renders as *nothing* — the page silently loses a section, and lychee
  cannot see `{% include %}` at all since it is template syntax, not a Markdown link. To fix,
  correct the `../` depth, or switch to
  `{% include "https://app.gitbook.com/s/<spaceId>/~/reusable/<reusableId>/" %}` when the snippet
  genuinely lives in another space. Added in DOCS-6372; gated in CI by `includecheck-pr.yml`
  since DOCS-6586, which is also when the resolver moved into its own
  `.claude/hooks/includecheck.sh`. **CI scans the whole tree while this runs on the changed
  files**, because deleting one shared `<space>/.gitbook/includes/` target breaks every page that
  includes it and none of those pages are in the diff — so expect CI to be able to fail on a page
  the author never opened, and reproduce it with
  `git ls-files -z -- '*.md' '*.html' | .claude/hooks/includecheck.sh --stdin0`. There is no
  acknowledgment path and should not be one: a dead include is always a bug.
- It fails a **relative link that leaves its own space** (`crossspacecheck.py`, DOCS-7156), such
  as `../../../../server/...` from a MaxScale page. Rewrite it as a space link,
  `{alias}/<published path>`; the message names the alias, and the published path can differ
  from the file path, so take it from the live URL. History-aware (main still has MaxScale ones
  that need the upstream fix too), no acknowledgment path, gated by `crossspacecheck-pr.yml`.
  The same script fails a **space link whose path ends in `.md`** (DOCS-7195), such as
  `{server}/x/page.md` or its expanded `app.gitbook.com` form: GitBook doesn't resolve it to the
  page. Drop the `.md`, and for a `README.md` link to its folder.
- It also fails a **Mermaid flowchart with edge labels** (`A -->|Yes| B`, `A -- No --> B`) that
  lacks the dark-mode contrast fix: an `%%{init}%%` directive setting `edgeLabelBackground` as
  the block's first line and `linkStyle default color:…` as its last, at >= 4.5:1. Without it,
  GitBook's dark theme draws the label at 4.43:1, which fails WCAG AA. The fix is
  `python3 .claude/hooks/mermaidcheck.py --fix <file>`; the convention is in
  `dev-docs/gitbook-syntax.md`. Gated tree-wide in CI by `mermaidcheck-pr.yml` (DOCS-6630). Needs
  python3, and SKIPs locally without it.
- It also fails a **frontmatter `description:` GitBook will render broken**: over 200 characters
  (GitBook cuts the subtitle and meta description there, mid-word, with no ellipsis), split by a
  blank line inside the `>-` block, containing Markdown such as backticks (descriptions are plain
  text, so they show literally), or just repeating the H1. Run by `desccheck.py`; gated on
  changed pages in CI by `desccheck-pr.yml` (DOCS-6763). Needs python3, and SKIPs locally
  without it.
- It also gates **GitBook heading anchors** — a link to `page.md#some-heading` whose anchor no
  longer exists. Gated in CI by `fragcheck-pr.yml` since DOCS-6524 (and `nightly-fragcheck.yml`
  catches the write paths that never open a PR — GitBook-UI syncs, the alias-expansion bot), so
  **this is an authoritative gate, not a local-only convenience: skipping it locally only defers
  the failure to the PR.** Unlike every other check here it is *history-aware*: it reports only
  anchors that resolved at `DOC_LINT_BASE` (default `HEAD`) and are dead now, so the ~1,272
  pre-existing dead anchors in the repo cannot fail unrelated work. **In CI that base is
  `github.event.pull_request.base.sha` — a lagging snapshot of `main`, recorded at a PR event and
  not refreshed as `main` advances — while the tree being scanned is the PR merged into current
  `main`.** It is not the branch point, and it lags harder than that sounds: DOCS-6539's failing
  run diffed against a `main` tip 47 commits and two days old, three hours after the commit that
  introduced the findings had landed. A PR whose recorded base predates a large `main` change
  therefore has that change inside its compared range and fails on findings it did not cause —
  DOCS-6539, a one-sentence wording fix to a single Galera page, drew all 344 dead anchors from
  `main`'s generated Plugin API sync (DOCS-6621). **The fix is to rebase onto current `main`** —
  the findings become pre-existing at the base and drop out. So before touching a single anchor,
  check whose commits the findings actually belong to; `git diff --name-only <base>..HEAD` against
  the reported paths settles it in one command. It scans the whole tree rather than the changed
  files, because renaming a heading breaks inbound links from pages the commit never touched —
  expect the findings to name files the user did not edit, and treat that as the point, not a bug.
  **Never "fix" an anchor by deleting a dot or a dash to match what lychee wants**:
  `lychee --include-fragments` uses a GitHub-flavoured slugger that disagrees with GitBook and is
  wrong in both directions (386 false positives and 213 misses on `main`), which is why this check
  exists at all. Check a doubtful anchor against the rendered page, or with
  `.claude/hooks/fragcheck.py validate <file>`. Needs python3 and a git work tree; missing either
  is a SKIP. Costs ~14s, so `DOC_LINT_SKIP_FRAGMENTS=1` skips it while iterating. Added in
  DOCS-6491.
- **GitBook anchors `##`, `###` and `####` only.** A `#####` heading renders as a bold paragraph
  with no `id`, so it cannot be linked to. When repairing a dead anchor, add the missing heading
  at `####` or shallower: promoting a bold pseudo-heading to `#####` looks like a fix, drops the
  dead-anchor count, and still lands the reader at the top of the page (DOCS-6503). A link to one
  is reported `[unanchored-heading]`. A heading GitBook transliterates and the rules cannot
  reproduce — `中国` publishes as `zhong-guo` — is listed by `.claude/hooks/fragcheck.py risky`
  and reported `[uncertain-slug]`, never silently resolved against a guess.
- **Cross-space links are checked too** (DOCS-6608): an `app.gitbook.com/.../s/<space>/<path>#x`
  or `{alias}/<path>#x` link has its anchor checked on the target space's page. Its `<path>` is
  the page's position in that space's `SUMMARY.md`, **not** its file path, so write the nav path
  without `.md`. GitBook cannot resolve a file path, and it renders the link as a raw editor URL
  that readers can't open. The same gate therefore fails a PR that moves a `SUMMARY.md` entry
  other spaces link to, and lists every link that stops resolving.
- The same gate catches a heading that publishes **another heading's** anchor. Duplicate a
  heading line for a new section, edit its text but leave its `<a href="#x" id="x">` behind, and
  GitBook honours that explicit id over the text slug: the two sections share one anchor, the
  second dedupes to `-1`, and neither owns the anchor a reader expects. Every link still
  resolves, just to the wrong section, so no link checker — this one included — can see it from
  the links alone. `.claude/hooks/fragcheck.py ids` lists them. **A heading whose explicit id is
  a deliberate historical KB anchor for its own text is not flagged, and must not be
  "normalised"** — those ids exist to keep old inbound links working, and rewriting them breaks
  exactly what they preserve. On `main` 48 headings differed from their text slug and only 8 were
  defects, so treating the wide class as the bug would be a 6× overstatement. Added in DOCS-6492.
- It also gates **orphaned pages** — a page file with no entry in its space's `SUMMARY.md`.
  GitBook publishes only what `SUMMARY.md` lists, so the page never renders, and no other check
  here can see it: the markup is valid (codespell PASSes) and the links resolve (lychee PASSes);
  the page is simply never built. DOCS-6566 is the case — `dde0fb263` added four post-download
  pages without touching `platform/SUMMARY.md` and they sat unpublished for eight days with every
  gate green, until a reader reported them. Like the anchor gate it is **history-aware**, and for
  the same reason: the repo carries a standing orphan backlog (219 when DOCS-6586 was filed, 44
  on 2026-09-17 — **take it fresh with `navcheck.py check`, never quote a figure from a
  document**), so it reports only pages newly orphaned against `DOC_LINT_BASE` — added with no
  nav entry, or de-listed while the file survives. Needs python3 and a git work tree; missing
  either is a SKIP. Costs ~40 ms, so there is no skip flag. Gated in CI by `navcheck-pr.yml`
  since DOCS-6586. A deliberately unlisted page is legitimate, and the acknowledgment is
  **checked in** — an `orphan:` entry with a reason in `.claude/hooks/doc-lint-allow.yml`, which
  is what the CI gate reads. Add the entry rather than reaching for the environment variable, and
  tell the user what reason you wrote; report it as FAIL when unverified, WARN when acknowledged.
  `DOC_LINT_ALLOW_ORPHAN='<path>'` remains a local one-off. For triage,
  `.claude/hooks/navcheck.py check [path ...]` lists every current orphan, not just the new ones,
  and `navcheck.py stale` audits the register. Added in DOCS-6567.
- It also fails a page **newly published at a URL that doesn't match its file path**
  (`urlcheck.py`, DOCS-7069): GitBook builds the URL from `SUMMARY.md` nesting, group headings,
  and the lowercased file name, not from the folder. The message gives the path that would match;
  moving the file there changes nothing for readers, so recommend that over changing
  `SUMMARY.md`, which changes the URL. History-aware like the orphan check, gated in CI by
  `urlcheck-pr.yml`. GridGain paths are not checked for now. A page synced from another repo is
  acknowledged with a `url-path:` entry in `.claude/hooks/doc-lint-allow.yml`.
- It also flags a **gutted page** — any file that lost more than 40% of its lines *net*
  (deletions minus additions; min 20 lines lost, pre-image ≥ 30 lines) against `DOC_LINT_BASE`
  (default `HEAD`). Gated in CI by `shrinkcheck-pr.yml` since DOCS-6586; needs python3, and
  missing it is a SKIP. This catches what the other checks
  structurally cannot: a page that loses most of its body while the surviving markup stays valid
  and the remaining links resolve, so codespell and lychee both PASS. DOCS-6442 is the case —
  a campaign meant to remove one `{% columns %}` content-ref block from the Storage Engines
  landing page removed 23 of 24 (298 lines → 22, 24 content-refs → 1) with `SUMMARY.md`
  untouched, so nav listed 27 engines and the page listed one.
  **Do not silence this by reflex.** Verify the page first: for a landing page, compare its
  content-ref count with the space's `SUMMARY.md` children (`SUMMARY.md` is authoritative for
  nav — it is what DOCS-6442 used to rebuild the page). If the shrink is genuinely intended, add
  a `shrink:` entry with its reason to `.claude/hooks/doc-lint-allow.yml` — that file, not the
  environment variable, is what CI reads — and tell the user what you wrote.
  `DOC_LINT_ALLOW_SHRINK='<path>'` remains a local one-off. Report it as FAIL when unverified,
  WARN when acknowledged.
- **The acknowledgment register itself can fail the gate**, and that is not a finding about any
  page: an entry whose page has since been listed in `SUMMARY.md` or deleted is **stale** and
  must be removed in the same PR, and a register that does not parse is exit 2 rather than being
  read as empty. Both guards name the line to delete. Report a stale entry as FAIL against the
  register, not against the page it names, and never "fix" it by adding more entries. The format
  and its rules: `dev-docs/cookbook-pre-pr.md` § 1a, and `.claude/hooks/allowlist.py`'s header.

The remaining checks below are **best-effort, LLM-performed heuristics** — report them as
warnings, not hard failures, and **ignore anything inside fenced code blocks (```) or
`{% code %}` blocks** (SQL/JSON/protocol samples legitimately contain `{`, `%`, raw URLs, and
brace-like text that would otherwise false-positive).

### 3. Frontmatter

For each changed page, confirm it opens with a YAML frontmatter block containing
`description:`. Flag new pages missing it. `icon:` is recommended, not required.

### 4. GitBook blocks balanced (heuristic)

Outside code blocks, check that block tags pair up:

- `{% hint %}` ↔ `{% endhint %}`, and every hint `style=` is one of
  `info`/`warning`/`danger`/`success` (flag `tip`/`warn`).
- `{% tabs %}`/`{% endtabs %}`, `{% tab %}`/`{% endtab %}`.
- `{% code %}`/`{% endcode %}`, `{% content-ref %}`/`{% endcontent-ref %}`.

Treat an apparent imbalance as a **warning** to confirm with the user, not a definite error —
a `{%`-like fragment inside a code sample is not a real block.

### 5. Link style (heuristic)

- Same-space links should be relative `.md` paths.
- Cross-space links should use `{alias}` (see `dev-docs/link-aliases.md`), not raw
  `app.gitbook.com` URLs. Flag any raw GitBook URL **in prose** (not in code samples).

### 6. SUMMARY.md consistency

**The orphan half of this is now automated** — `doc-lint.sh` fails on a page with no nav entry
(see the orphan gate above), so don't re-derive it by hand or second-guess its verdict. Until
DOCS-6567 this bullet was the repo's *only* orphan check, and being an LLM heuristic that runs
only when someone invokes the skill is exactly how DOCS-6566 shipped four unpublished pages.

What remains for you, because the automated gate does not cover it:

- `SUMMARY.md` entries pointing at **non-existent files** (the dangling direction — a nav entry
  whose target was deleted or renamed).
- Whether a moved/renamed page's entry sits in the **right place** in the tree and reads sensibly
  in context — ordering and nesting are editorial, not mechanical.

(Note: the nightly error-sync job legitimately auto-commits `server/SUMMARY.md` — don't treat its
entries as anomalies.)

### 7. Fact-check report present (heuristic, paper trail)

If the current branch is a `DOCS-XXXX` branch **and** the changed set includes doc-content pages,
check the paper trail (`dev-docs/cookbook-fact-trail.md`): read `reports_dir` from
`.claude/doc-sources.local.json` and find the ticket's report (it's grouped by space:
`find "$reports_dir" -type d -name 'DOCS-XXXX' -not -path '*/runs/*'`, then `report.md`). As a
light sanity pass, confirm the report's `Doc location` entries still point at files in the changed
set.

Treat a missing report or stale doc locations as a **warning**, not a failure — surface it so the
author runs `/doc-ticket` (to generate it) or `/verify-claims DOCS-XXXX` (to re-audit), and note
it's `SKIPPED` if `reports_dir` isn't configured or the branch isn't a `DOCS-XXXX` branch.

## Output

Report a compact summary, e.g.:

```
docs-check on 3 files:
  codespell ...... PASS
  lychee ......... FAIL (2 broken links — see below)
  includes ....... FAIL (dead include in platform/post-download/x.md:22)
  orphan pages ... FAIL (platform/post-download/x.md has no SUMMARY.md entry)
  gutted pages ... FAIL (storage-engines/README.md lost 93% of its lines net)
  ack register ... WARN (doc-lint-allow.yml:12 — page is listed again, delete the entry)
  frontmatter .... PASS
  gitbook blocks . FAIL (unclosed {% tabs %} in server/foo.md)
  link style ..... PASS
  SUMMARY.md ..... PASS
  fact-check ..... WARN (no report for DOCS-1234 under reports_dir — run /doc-ticket)
```

List each failure with file:line and a concrete fix. Don't auto-fix unless the user asks;
when you do fix, re-run the affected check to confirm.

## Notes

- This is a convenience gate; **CI is authoritative**. If a checker is missing locally, say so
  and remind the user CI will still run it.
- Do not modify `.github/workflows/*`, `help-tables/` (generated), or expand `{alias}` links.
