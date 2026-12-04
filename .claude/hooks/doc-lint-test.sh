#!/usr/bin/env bash
#
# doc-lint-test.sh — regression suite for doc-lint.sh.
#
# Usage:   .claude/hooks/doc-lint-test.sh [--keep] [--verbose]
#          --keep     leave the sandbox behind and print its path
#          --verbose  print the captured stdout/stderr of every case
# Exit:    0 = every case passed, 1 = at least one case failed,
#          2 = the suite could not set itself up (missing doc-lint.sh, no git, ...)
#
# WHY THIS EXISTS
#   Nothing used to run doc-lint.sh outside the Claude Code pre-commit hook, and that hook
#   "only gates commits that Claude Code makes via the Bash tool" (pre-commit.sh header) — so
#   human, IDE and GitBook-UI commits never invoked it. DOCS-6409 is what that costs: a mktemp
#   template with no X characters made the script exit 2 on every GNU-coreutils run from
#   f2b5e332c (2026-08-05) until 2026-08-18 — 135 commits — and because the failing line sat
#   BEFORE the checks, it silently took the include resolver down with it. On macOS/BSD mktemp
#   the same line worked fine, so the only machine that could have noticed was a Linux one, and
#   no Linux ever ran the script.
#
#   That is the failure class this suite is aimed at: the script's own plumbing, on a platform
#   the author is not using. It is wired into CI by .github/workflows/doc-lint-test.yml, which
#   runs it on ubuntu-latest on every PR — deliberately NOT only when the hooks change, because
#   DOCS-6409 was not caused by an edit to the script. It was caused by the script meeting
#   different coreutils.
#
# WHAT IT COVERS AND WHAT IT DOES NOT
#   It exercises the GitBook `{% include %}` resolver (DOCS-6372, gated in CI by
#   includecheck-pr.yml), the net line-loss "gutted page" guard (DOCS-6470, for the DOCS-6442
#   class, gated by shrinkcheck-pr.yml), the orphaned-page guard (DOCS-6567, gated by
#   navcheck-pr.yml) and the acknowledgment register those last two read (DOCS-6586) — plus the
#   plumbing every check sits behind: the repo-root config guard, the argument filter, the
#   env-var knobs, and the tool-missing SKIP branches.
#
#   As of DOCS-6586 every check exercised here has a CI counterpart, so this suite is no longer
#   the last line of defence for any of them — but it is still the only thing that exercises the
#   SCRIPT, on a platform the author is not using, which is the DOCS-6409 class. The one check
#   that stays local-only is the retired-Knowledge-Base link rule (doc-lint.sh, DOC_LINT_ALLOW_KB)
#   — for that one this suite IS the only gate.
#
#   codespell and lychee are gated separately by codespell.yml and link-check-pr.yml, so their
#   flag sets are not what this suite guards. What it does guard is that doc-lint REACHES them:
#   the two cases marked "needs codespell" / "needs lychee" run only when the tool is on PATH,
#   and prove the present-branch fires at all. That is the assertion DOCS-6409 would have failed.
#
#   The heading-anchor check is not covered here. It has its own CI gate (fragcheck-pr.yml,
#   DOCS-6524) and fragcheck.py is absent from the sandbox, so what this suite asserts about it
#   is only that its absence is a SKIP rather than a crash.
#
# TWO RULES THAT COME STRAIGHT FROM HOW DOCS-6409 HID
#   1. NEVER PIPE THE SCRIPT UNDER TEST. Per DOCS-6409 impact note 4, `doc-lint.sh ... | tail`
#      returns the PIPE's status, so a hard exit-2 failure reads as a clean 0 — which is how the
#      regression stayed hidden. Every invocation here redirects to files and reads $? directly.
#   2. ASSERT THE SKIP BRANCHES. A missing tool must print a notice and still exit 0. A
#      regression there would either turn advisory notices into hard failures or, worse, turn a
#      real failure into a silent pass.
#
# Determinism: every case runs with PATH trimmed to /usr/bin:/bin, where codespell and lychee are
# absent on both ubuntu-latest and macOS, so the baseline behaviour is identical on the runner
# and on a laptop. The two tool-dependent cases put the ambient tool's directory back on the
# front of that PATH. On macOS /bin/bash is 3.2, which is the portability floor doc-lint.sh
# claims in its own header — so running this locally tests that claim for free.
#
# Portability: no mapfile, no associative arrays, no `local -n` — bash 3.2 safe, like the script
# it tests.

set -uo pipefail

KEEP=0
VERBOSE=0
for arg in "$@"; do
  case "$arg" in
    --keep)    KEEP=1 ;;
    --verbose) VERBOSE=1 ;;
    -h|--help) sed -n '3,8p' "$0"; exit 0 ;;
    *) echo "doc-lint-test: unknown option '$arg'" >&2; exit 2 ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOC_LINT="$SCRIPT_DIR/doc-lint.sh"

[ -x "$DOC_LINT" ] || { echo "doc-lint-test: $DOC_LINT not found or not executable" >&2; exit 2; }
command -v git >/dev/null 2>&1 || { echo "doc-lint-test: git is required" >&2; exit 2; }

# The minimal PATH the cases run under. codespell and lychee are never here; git, awk, wc, tr,
# grep, basename and mktemp always are (verified on ubuntu-latest and macOS).
MIN_PATH='/usr/bin:/bin'

# Ambient locations of the optional tools, resolved BEFORE PATH is trimmed, so a tool-dependent
# case can put just that one back.
CODESPELL_DIR=''
LYCHEE_DIR=''
if p="$(command -v codespell 2>/dev/null)"; then CODESPELL_DIR="$(dirname "$p")"; fi
if p="$(command -v lychee 2>/dev/null)";    then LYCHEE_DIR="$(dirname "$p")"; fi

# --- sandbox ---------------------------------------------------------------------------------
SANDBOX="$(mktemp -d "${TMPDIR:-/tmp}/doclint-test.XXXXXX")" || {
  echo "doc-lint-test: mktemp -d failed" >&2; exit 2; }
NAVBOX=''
OUT="$SANDBOX/.stdout"
ERR="$SANDBOX/.stderr"

cleanup() {
  if [ "$KEEP" = "1" ]; then
    echo "Sandbox kept at: $SANDBOX" >&2
    [ -n "$NAVBOX" ] && echo "Orphan sandbox kept at: $NAVBOX" >&2
  else
    rm -rf "$SANDBOX"
    [ -n "$NAVBOX" ] && rm -rf "$NAVBOX"
  fi
}
trap cleanup EXIT

# gen_lines <n> <path> — a file of n numbered lines, spelling-clean and link-free.
gen_lines() {
  local n="$1" path="$2" i=1
  mkdir -p "$(dirname "$path")"
  : > "$path"
  while [ "$i" -le "$n" ]; do
    printf 'Paragraph %d of the fixture page.\n\n' "$i" >> "$path"
    i=$((i + 1))
  done
}

build_sandbox() {
  mkdir -p "$SANDBOX/server/includes" "$SANDBOX/maxscale" \
           "$SANDBOX/.gitbook/includes" "$SANDBOX/dev-docs" "$SANDBOX/.claude" \
           "$SANDBOX/.claude/hooks"

  # The repo-root marker doc-lint.sh insists on. Carries one ignore word so the
  # "-I .codespellignore is honoured" case has something to be ignored. Spliced for the same
  # reason as the fixtures below.
  printf '%s\n' "reci""eve" > "$SANDBOX/.codespellignore"

  printf '# Clean Page\n\nNothing here trips any check.\n' > "$SANDBOX/server/clean.md"
  printf '# No Links\n\nA page with no links at all.\n'     > "$SANDBOX/server/nolinks.md"
  printf '# Target\n\nInclude target.\n'                    > "$SANDBOX/server/includes/real.md"
  printf '# Cross Space Target\n\nIn another space.\n'      > "$SANDBOX/maxscale/included.md"

  # Include fixtures.
  printf '# Good Include\n\n{%% include "includes/real.md" %%}\n' \
    > "$SANDBOX/server/ok-include.md"
  printf '# Dead Include\n\n{%% include "../.gitbook/includes/nope.md" %%}\n' \
    > "$SANDBOX/server/dead-include.md"
  printf '# Cross Space Include\n\n{%% include "../maxscale/included.md" %%}\n' \
    > "$SANDBOX/server/cross-space.md"
  printf '# Remote Include\n\n{%% include "https://app.gitbook.com/s/x/~/reusable/y/" %%}\n' \
    > "$SANDBOX/server/remote-include.md"
  # Both directories are exempt from the include resolver: they document the syntax with
  # placeholders that are not meant to resolve.
  # A path with a space in it, for the --stdin0 case. The whole point of NUL-delimiting is that
  # this cannot split into two arguments, and a space is the cheapest way to prove it.
  printf '# Spaced Name\n\n{%% include "../.gitbook/includes/nope.md" %%}\n' \
    > "$SANDBOX/server/dead include with spaces.md"
  printf '# Docs About Includes\n\n{%% include "nope.md" %%}\n' > "$SANDBOX/dev-docs/exempt.md"
  printf '# Hook Notes\n\n{%% include "nope.md" %%}\n'          > "$SANDBOX/.claude/exempt.md"

  # Files the shrink guard needs a base revision for. Sizes are picked to isolate one
  # threshold each; see the cases.
  gen_lines 120 "$SANDBOX/server/gutted.md"      # 240 lines -> well over every threshold
  gen_lines  10 "$SANDBOX/server/tiny.md"        #  20 lines -> under SHRINK_FLOOR (30)
  gen_lines  20 "$SANDBOX/server/small-loss.md"  #  40 lines -> can lose <SHRINK_MIN net
  gen_lines  50 "$SANDBOX/server/modest.md"      # 100 lines -> 25% loss: under PCT, over MIN
  # A path with a space, for shrinkcheck.py's --stdin0 branch. NUL-delimiting exists so that
  # this cannot split into two arguments, and a space is the cheapest way to prove it did not.
  gen_lines 120 "$SANDBOX/server/gutted with spaces.md"

  # codespell fixtures. The misspellings are spliced across a quote boundary on purpose: written
  # whole, they would make this file itself a permanent false positive in every repo-wide
  # codespell sweep. codespell tokenizes on word characters, so it only ever sees the halves.
  typo="te""h"           # a misspelling of "the"
  ignored="reci""eve"    # a misspelling of "receive" -- the word in the sandbox .codespellignore
  printf '# Typo\n\nPlease %s file.\n' "$typo"    > "$SANDBOX/server/typo.md"
  printf '# Nav\n\n* [%s](clean.md)\n'  "$typo"    > "$SANDBOX/server/SUMMARY.md"
  printf '# Ignored\n\nPlease %s.\n'    "$ignored" > "$SANDBOX/server/ignored-word.md"

  # lychee fixture: a relative target that does not exist. No network needed.
  printf '# Bad Link\n\n[gone](./does-not-exist.md)\n' > "$SANDBOX/server/badlink.md"

  # A stub lychee, for the one branch no installed lychee can reach any more. doc-lint.sh
  # swallows lychee's "No links were found" to mirror the workflow's failIfEmpty: false
  # (DOCS-6272) -- but failIfEmpty is a lychee-ACTION option: the action runs its own emptiness
  # check, while the lychee BINARY has exited 0 on a link-free file since ~0.16 (verified on
  # 0.24.2). So the carve-out is a compatibility shim for older local binaries, inert against a
  # current one, and a real-lychee fixture cannot exercise it. The stub can, which keeps the shim
  # from rotting into dead code that a future cleanup deletes by accident rather than on purpose.
  mkdir -p "$SANDBOX/stub"
  printf '#!/bin/sh\necho "No links were found"\nexit 2\n' > "$SANDBOX/stub/lychee"
  chmod +x "$SANDBOX/stub/lychee"

  # Not a Markdown/HTML path, so the argument filter must drop it.
  printf 'not markdown\n' > "$SANDBOX/server/notes.txt"

  # Paired version-include fixtures (DOCS-6734). A self-contained mini-repo under vc/, NOT files
  # at the sandbox root: versioncheck.py is tree-wide and roots itself at the nearest
  # .codespellignore, so a mismatched pair at the root would fail every other case in this suite.
  # Its own marker confines it to the case that asks for it -- and leaves the root sandbox with no
  # includes directories at all, which is exactly what the SKIP case needs.
  mkdir -p "$SANDBOX/vc/release-notes/.gitbook/includes" \
           "$SANDBOX/vc/platform/.gitbook/includes"
  : > "$SANDBOX/vc/.codespellignore"
  printf '# Clean Page\n\nNothing here trips any check.\n' > "$SANDBOX/vc/clean.md"
  vcr="$SANDBOX/vc/release-notes/.gitbook/includes"
  # One disagreeing pair: the release-notes side bumped to 3.4.11, the platform side left behind.
  printf -- '---\ntitle: latest-c\n---\n\n<p><strong>3.4.11</strong></p>\n' > "$vcr/latest-c.md"
  printf -- '---\ntitle: most-recent-c\n---\n\n* The most recent release is 3.4.9, released on 1 Jan 2026\n' \
    > "$SANDBOX/vc/platform/.gitbook/includes/most-recent-c.md"
  # The two NO_PLATFORM_INCLUDE connectors, present so the fixture reports ONLY the disagreement.
  # Their absence is a stale-exemption finding by design -- the register prunes itself -- and
  # leaving them out would make this case pass for three reasons instead of the one it names.
  printf -- '---\ntitle: latest-cpp\n---\n\n<p><strong>1.1.8</strong></p>\n'   > "$vcr/latest-cpp.md"
  printf -- '---\ntitle: latest-r2dbc\n---\n\n<p><strong>1.4.2</strong></p>\n' > "$vcr/latest-r2dbc.md"

  # no-standalone register fixtures (DOCS-6734). Its own mini-repo under pd/ for the same reason
  # vc/ is one: the audit roots itself at the nearest .codespellignore and reads the register
  # beside it, so a register here must not be the register every other case sees.
  mkdir -p "$SANDBOX/pd/.claude/hooks" "$SANDBOX/pd/platform/post-download" \
           "$SANDBOX/pd/release-notes/connectors/c/3.4" \
           "$SANDBOX/pd/release-notes/connectors/c/changelogs/3.4"
  : > "$SANDBOX/pd/.codespellignore"
  printf '# Clean Page\n\nNothing here trips any check.\n' > "$SANDBOX/pd/clean.md"
  printf '# Connector/C 3.4.10 Release Notes\n' \
    > "$SANDBOX/pd/release-notes/connectors/c/3.4/3.4.10.md"
  printf '# Connector/C 3.4.10 Changelog\n' \
    > "$SANDBOX/pd/release-notes/connectors/c/changelogs/3.4/3.4.10.md"
  printf '# Post Download\n' > "$SANDBOX/pd/platform/post-download/README.md"

  # Mermaid edge-label contrast fixtures (DOCS-6630). Quoted heredocs, not printf: the init
  # directive starts with `%%{`, which printf would read as a format.
  mkdir -p "$SANDBOX/server/mermaid"
  cat > "$SANDBOX/server/mermaid/unfixed.md" <<'MD'
# Unfixed

```mermaid
flowchart TD
    A[Start] -->|Yes| B[End]
```
MD
  cat > "$SANDBOX/server/mermaid/fixed.md" <<'MD'
# Fixed

```mermaid
%%{init: {"themeVariables": {"edgeLabelBackground": "#eef2ff"}}}%%
flowchart TD
    A[Start] -- No --> B[End]
    linkStyle default color:#111111
```
MD
  # The one-line fix first proposed on DOCS-6630. It measured 1.44:1 in the dark theme, so it
  # must fail: it sets no text colour.
  cat > "$SANDBOX/server/mermaid/ticket-variant.md" <<'MD'
# Ticket Variant

```mermaid
%%{init: {"themeVariables": {"edgeLabelBackground": "#eef2ff", "tertiaryTextColor": "#111111"}}}%%
flowchart TD
    A -->|Yes| B
```
MD
  cat > "$SANDBOX/server/mermaid/low-contrast.md" <<'MD'
# Low Contrast

```mermaid
%%{init: {"themeVariables": {"edgeLabelBackground": "#eef2ff"}}}%%
graph LR
    A -->|Yes| B
    linkStyle default color:#cccccc
```
MD
  # Nothing to fix: no edge labels, a `--` and a `|` inside node text and the description, and a
  # non-flowchart diagram with labelled arrows.
  cat > "$SANDBOX/server/mermaid/unlabelled.md" <<'MD'
# Unlabelled

```mermaid
flowchart LR
    accTitle: Two nodes
    accDescr { A -- to --> B, with a | in it }
    A["a -- b --> c"] --> B[x | y]
```

```mermaid
sequenceDiagram
    A->>B: hello
```
MD
  # The regression that shipped in the first draft: the asymmetric-node rule (`A>text]`) ate the
  # arrowhead and the label of `-->|build| Image[image]`, hiding 13 labelled diagrams.
  cat > "$SANDBOX/server/mermaid/pipe-before-node.md" <<'MD'
# Pipe Before Node

```mermaid
flowchart LR
    Dockerfile[Dockerfile] -->|build| Image[image]
```
MD
  cp "$SANDBOX/server/mermaid/unfixed.md" "$SANDBOX/server/mermaid/unfixed with spaces.md"

  # Page-description fixtures (DOCS-6763). GitBook cuts a description at 200 characters and
  # renders it as plain text, so each of these is a defect a reader would see.
  mkdir -p "$SANDBOX/server/desc" "$SANDBOX/agent-skills/desc"
  cat > "$SANDBOX/server/desc/clean.md" <<'MD'
---
description: >-
  A short, plain description that says what the page covers, well under the
  limit.
---

# Clean Description
MD
  # 201 characters once folded: one over the limit, so the boundary itself is tested.
  { printf -- '---\ndescription: >-\n  '; printf 'x%.0s' $(seq 1 201); printf '\n---\n\n# Long\n'; } \
    > "$SANDBOX/server/desc/long.md"
  { printf -- '---\ndescription: >-\n  '; printf 'x%.0s' $(seq 1 200); printf '\n---\n\n# Exactly 200\n'; } \
    > "$SANDBOX/server/desc/exactly-200.md"
  # The MaxScale Exasolrouter shape before #1184: a blank line inside the folded scalar.
  cat > "$SANDBOX/server/desc/blank-line.md" <<'MD'
---
description: >-
  First paragraph.

  Second paragraph.
---

# Blank Line
MD
  cat > "$SANDBOX/server/desc/backtick.md" <<'MD'
---
description: Load time zones with the `mariadb-tzinfo-to-sql` utility.
---

# Backtick
MD
  cat > "$SANDBOX/server/desc/title.md" <<'MD'
---
description: 'Step 9: Import Data'
---

# Step 9: Import Data
MD
  # `<` and `&` are HTML-escaped by GitBook and render as written, so they must NOT fail.
  cat > "$SANDBOX/server/desc/angle.md" <<'MD'
---
description: Delete a restore with a DELETE call to /restores/<ID> & an API key.
---

# Angle
MD
  # Outside every GitBook space: a SKILL.md description is agent-trigger text, long on purpose.
  cp "$SANDBOX/server/desc/long.md" "$SANDBOX/agent-skills/desc/SKILL.md"
  cp "$SANDBOX/server/desc/long.md" "$SANDBOX/server/desc/long with spaces.md"

  (
    cd "$SANDBOX" || exit 1
    git init -q -b main . >/dev/null 2>&1 || git init -q . >/dev/null 2>&1
    git config user.name  'doc-lint test'
    git config user.email 'doc-lint-test@example.invalid'
    git config commit.gpgsign false
    git add -A >/dev/null
    git commit -q -m 'fixtures' >/dev/null
  ) || return 1

  # Post-commit edits, so the working tree differs from HEAD for the shrink guard.
  gen_lines  10 "$SANDBOX/server/gutted.md"       # 240 -> 20: net 220 of 240 (92%)
  gen_lines   1 "$SANDBOX/server/tiny.md"         #  20 ->  2: pre-image under the floor
  gen_lines  11 "$SANDBOX/server/small-loss.md"   #  40 -> 22: net 18, under SHRINK_MIN (20)
  gen_lines  37 "$SANDBOX/server/modest.md"       # 100 -> 74: net 26, 26% — under PCT (40)
  gen_lines  10 "$SANDBOX/server/gutted with spaces.md"   # 240 -> 20, as above
  # Never committed, so the guard has no pre-image to compare against.
  gen_lines 120 "$SANDBOX/server/brand-new.md"
}

# --- the orphan sandbox ----------------------------------------------------------------------
# A SECOND throwaway repo, and it has to be separate. navcheck.py is deliberately absent from
# the main sandbox, which is what makes its SKIP branch testable there -- but the deeper reason
# is cross-talk. `spaces_for()` scans every space that the named paths belong to, not just the
# named files, so one unlisted page anywhere in `server/` is reported by EVERY case that passes
# a server/ path. Measured before writing this: dropping navcheck.py into the main sandbox makes
# it report server/brand-new.md -- a shrink-guard fixture, created post-commit and so newly
# orphaned -- and most of the suite goes red. (DOCS-6586's description predicted the opposite
# problem, that the main sandbox has no SUMMARY.md and orphan cases would vacuously pass;
# server/SUMMARY.md has existed since the codespell exclusion case was added.)
#
# This one installs navcheck.py at .claude/hooks/ so doc-lint.sh's delegation is exercised too.
NAVBOX=''

build_navbox() {
  NAVBOX="$(mktemp -d "${TMPDIR:-/tmp}/doclint-nav.XXXXXX")" || return 1

  mkdir -p "$NAVBOX/.claude/hooks" "$NAVBOX/alpha/sub" "$NAVBOX/alpha/.gitbook/includes" \
           "$NAVBOX/beta" "$NAVBOX/notaspace"

  # doc-lint.sh's repo-root marker, and the scripts it delegates to. navcheck.py is copied
  # rather than symlinked so the fixture keeps working if the checkout moves.
  : > "$NAVBOX/.codespellignore"
  cp "$SCRIPT_DIR/navcheck.py"     "$NAVBOX/.claude/hooks/navcheck.py"
  cp "$SCRIPT_DIR/includecheck.sh" "$NAVBOX/.claude/hooks/includecheck.sh"
  cp "$SCRIPT_DIR/crossspacecheck.py" "$NAVBOX/.claude/hooks/crossspacecheck.py"
  # navcheck.py imports allowlist.py for the acknowledgment register (DOCS-6586) and treats its
  # absence as a broken checkout rather than a missing tool, so the copy is not optional -- and
  # one case below deletes it on purpose to assert exactly that.
  cp "$SCRIPT_DIR/allowlist.py"    "$NAVBOX/.claude/hooks/allowlist.py"
  cp "$SCRIPT_DIR/shrinkcheck.py"  "$NAVBOX/.claude/hooks/shrinkcheck.py"
  # urlcheck.py reuses navcheck.py's helpers and reads the same register (DOCS-7069).
  cp "$SCRIPT_DIR/urlcheck.py"     "$NAVBOX/.claude/hooks/urlcheck.py"

  # Ignored paths, for the enumeration case. `scratch/` is the shape that motivated the fix:
  # /graphify writes GRAPH_REPORT.md into the tree, git ignores it, and os.walk did not.
  printf 'scratch/\n*.tmp.md\n' > "$NAVBOX/.gitignore"

  # alpha: a space (it has a SUMMARY.md). Two listed pages, one nested, one committed orphan.
  printf '# Alpha\n\n* [Listed](listed.md)\n* [Nested](sub/nested-listed.md)\n* [Nav To Delete](deleted-nav.md)\n' \
    > "$NAVBOX/alpha/SUMMARY.md"
  printf '# Listed\n\nListed in nav.\n'        > "$NAVBOX/alpha/listed.md"
  printf '# Nested\n\nListed in nav.\n'        > "$NAVBOX/alpha/sub/nested-listed.md"
  printf '# Nav To Delete\n\nListed now.\n'    > "$NAVBOX/alpha/deleted-nav.md"
  # Committed and unlisted: the 219-orphan backlog in miniature. Must stay quiet.
  printf '# Old Orphan\n\nUnlisted since the base revision.\n' \
    > "$NAVBOX/alpha/preexisting-orphan.md"
  # Never a page: pulled in by {% include %}, never nav-listed.
  printf '# Snippet\n\nIncluded, not published.\n' \
    > "$NAVBOX/alpha/.gitbook/includes/snippet.md"

  # beta: a second space, to prove one space's orphan is not reported for another's paths.
  printf '# Beta\n\n* [Listed](listed.md)\n' > "$NAVBOX/beta/SUMMARY.md"
  # Its committed link into alpha is the cross-space backlog in miniature (DOCS-7156): it must
  # stay quiet under `crossspacecheck.py new`.
  printf '# Beta Listed\n\nListed in nav. See [Alpha](../alpha/listed.md).\n' > "$NAVBOX/beta/listed.md"

  # Not a space: no SUMMARY.md. This is what keeps dev-docs/, .claude/ and help-tables/ out
  # without navcheck.py having to name them, so it must never be reported.
  printf '# Not A Space\n\nNo SUMMARY.md beside me.\n' > "$NAVBOX/notaspace/page.md"

  (
    cd "$NAVBOX" || exit 1
    git init -q -b main . >/dev/null 2>&1 || git init -q . >/dev/null 2>&1
    git config user.name  'doc-lint test'
    git config user.email 'doc-lint-test@example.invalid'
    git config commit.gpgsign false
    git add -A >/dev/null
    git commit -q -m 'nav fixtures' >/dev/null
  ) || return 1

  # pd/ is its own repo, initialised AFTER the sandbox commit above so the outer repo never
  # sees it as embedded. The new-page gate reads its base side from the object store of the repo
  # it is rooted at, and refuses to run if that is not the top of the tree (a nested tree would
  # answer for the outer repo and call every page new) -- so the gate cases need a real HEAD here.
  (
    cd "$SANDBOX/pd" || exit 1
    git init -q -b main . >/dev/null 2>&1 || git init -q . >/dev/null 2>&1
    git config user.name  'doc-lint test'
    git config user.email 'doc-lint-test@example.invalid'
    git config commit.gpgsign false
    git add -A >/dev/null
    git commit -q -m 'post-download fixtures' >/dev/null
  ) || return 1
}

# --- assertions ------------------------------------------------------------------------------
PASSES=0
FAILURES=0
SKIPS=0
CURRENT=''
CASE_OK=1

# lint <cwd> <path-additions|-> <env-assignments...> -- <doc-lint args...>
# Runs doc-lint.sh with PATH trimmed to MIN_PATH (plus any additions), capturing stdout and
# stderr to separate files and $? into RC. Redirection, never a pipe — see rule 1 above.
RC=0
LINT_ROOT=''
lint() {
  local cwd="$1" path_add="$2"; shift 2
  local root="${LINT_ROOT:-$SANDBOX}"

  local use_path="$MIN_PATH"
  [ "$path_add" != '-' ] && use_path="$path_add:$MIN_PATH"

  # `env -i` so the case sees exactly the variables it names and nothing the caller's shell
  # happens to export -- a DOC_LINT_* left over in the ambient environment would otherwise make
  # results depend on who ran the suite.
  #
  # Built as ONE array rather than expanding a separate envs[] array, because expanding an empty
  # array under `set -u` is an error on bash 3.2 (macOS) -- the same trap this suite just found
  # in doc-lint.sh's norm_path.
  local cmd=(env -i "PATH=$use_path" "HOME=$SANDBOX" "TMPDIR=${TMPDIR:-/tmp}")
  while [ "$#" -gt 0 ] && [ "$1" != '--' ]; do cmd+=("$1"); shift; done
  shift  # drop the --
  cmd+=("$DOC_LINT" "$@")

  set +e
  ( cd "$root/$cwd" && "${cmd[@]}" ) > "$OUT" 2> "$ERR"
  RC=$?
  set -e

  if [ "$VERBOSE" = "1" ]; then
    echo "    stdout: $(wc -c < "$OUT" | tr -d ' ') bytes"
    sed 's/^/      | /' < "$ERR"
  fi
}

# inc <cwd> -- <includecheck args...>
# The same contract as lint(), against includecheck.sh directly. It exists because the script is
# now a CI entry point in its own right (includecheck-pr.yml), so its argument handling, its
# --stdin0 mode and its exit codes are a public surface, not internals reachable only through
# doc-lint.sh. Reads stdin from $INC_STDIN when that is set, so the --stdin0 branch is testable.
INCLUDECHECK="$SCRIPT_DIR/includecheck.sh"
INC_STDIN=''
inc() {
  local cwd="$1"; shift
  [ "$1" = '--' ] && shift

  set +e
  if [ -n "$INC_STDIN" ]; then
    ( cd "$SANDBOX/$cwd" && env -i "PATH=$MIN_PATH" "HOME=$SANDBOX" \
        bash "$INCLUDECHECK" "$@" < "$INC_STDIN" ) > "$OUT" 2> "$ERR"
  else
    ( cd "$SANDBOX/$cwd" && env -i "PATH=$MIN_PATH" "HOME=$SANDBOX" \
        bash "$INCLUDECHECK" "$@" < /dev/null ) > "$OUT" 2> "$ERR"
  fi
  RC=$?
  set -e
}

# nul_list <path> <name...> — write NUL-delimited names, the way `git ls-files -z` emits them.
nul_list() {
  local out="$1"; shift
  : > "$out"
  local n
  for n in "$@"; do printf '%s\0' "$n" >> "$out"; done
}

# xsc <crossspacecheck args...>
# crossspacecheck.py driven directly in the orphan sandbox, which has two spaces (alpha, beta).
xsc() {
  set +e
  ( cd "$NAVBOX" && env -i "PATH=$MIN_PATH" "HOME=$NAVBOX" \
      python3 "$NAVBOX/.claude/hooks/crossspacecheck.py" "$@" ) > "$OUT" 2> "$ERR"
  RC=$?
  set -e
  if [ "$VERBOSE" = "1" ]; then sed 's/^/      | /' < "$ERR"; fi
}

# nav <env-assignments...> -- <navcheck args...>
# navcheck.py driven directly, in the orphan sandbox. Its findings go to stderr and only the
# clean line to stdout, which is the contract doc-lint.sh's `>/dev/null` relies on, so both are
# captured separately here the same way lint() does it.
nav() {
  local cmd=(env -i "PATH=$MIN_PATH" "HOME=$NAVBOX")
  while [ "$#" -gt 0 ] && [ "$1" != '--' ]; do cmd+=("$1"); shift; done
  shift  # drop the --
  cmd+=(python3 "$NAVBOX/.claude/hooks/navcheck.py" "$@")

  set +e
  ( cd "$NAVBOX" && "${cmd[@]}" ) > "$OUT" 2> "$ERR"
  RC=$?
  set -e

  if [ "$VERBOSE" = "1" ]; then sed 's/^/      | /' < "$ERR"; fi
}

# Restore the orphan sandbox to its base revision: tracked files back, untracked AND ignored
# files gone. Each case builds only what it needs, so cases stay order-independent -- which
# matters more here than in the main sandbox, because these cases mutate SUMMARY.md.
navreset() {
  ( cd "$NAVBOX" && git checkout -q -- . && git clean -fdxq \
      -e .claude -e .codespellignore ) || return 1
  # The register is never committed in the fixture, and `git clean -e .claude` deliberately
  # keeps the whole directory, so a case that wrote one has to have it removed here or the
  # next case inherits its acknowledgments.
  rm -f "$NAVBOX/.claude/hooks/doc-lint-allow.yml"
}

# urlc <env-assignments...> -- <urlcheck args...>
# urlcheck.py driven directly, in the orphan sandbox, the same way nav() drives navcheck.py.
urlc() {
  local cmd=(env -i "PATH=$MIN_PATH" "HOME=$NAVBOX")
  while [ "$#" -gt 0 ] && [ "$1" != '--' ]; do cmd+=("$1"); shift; done
  shift  # drop the --
  cmd+=(python3 "$NAVBOX/.claude/hooks/urlcheck.py" "$@")

  set +e
  ( cd "$NAVBOX" && "${cmd[@]}" ) > "$OUT" 2> "$ERR"
  RC=$?
  set -e

  if [ "$VERBOSE" = "1" ]; then sed 's/^/      | /' < "$ERR"; fi
}

# shrink <env-assignments...> -- <shrinkcheck args...>
# shrinkcheck.py driven directly, which is how shrinkcheck-pr.yml drives it (DOCS-6586) -- so
# its argument handling, its --stdin0 mode, its counts line and its exit codes are a public
# surface rather than internals reachable only through doc-lint.sh. Findings go to stderr and
# the counts line to stdout, the contract both doc-lint.sh's `>/dev/null` and the workflow's
# non-vacuity assertion depend on, so the two are captured separately.
#   SHRINK_STDIN   a file to feed on stdin, for the --stdin0 branch
#   SHRINK_ROOT    the tree to run in (default: the main sandbox)
#   SHRINK_SCRIPT  the copy of the script to run (default: the one under test)
SHRINKCHECK="$SCRIPT_DIR/shrinkcheck.py"
SHRINK_STDIN=''
SHRINK_ROOT=''
SHRINK_SCRIPT=''
shrink() {
  local root="${SHRINK_ROOT:-$SANDBOX}"
  local script="${SHRINK_SCRIPT:-$SHRINKCHECK}"
  local cmd=(env -i "PATH=$MIN_PATH" "HOME=$root" "TMPDIR=${TMPDIR:-/tmp}")
  while [ "$#" -gt 0 ] && [ "$1" != '--' ]; do cmd+=("$1"); shift; done
  shift  # drop the --
  cmd+=(python3 "$script" "$@")

  set +e
  if [ -n "$SHRINK_STDIN" ]; then
    ( cd "$root" && "${cmd[@]}" < "$SHRINK_STDIN" ) > "$OUT" 2> "$ERR"
  else
    ( cd "$root" && "${cmd[@]}" < /dev/null ) > "$OUT" 2> "$ERR"
  fi
  RC=$?
  set -e

  if [ "$VERBOSE" = "1" ]; then sed 's/^/      | /' < "$ERR"; fi
}

# al <allowlist.py args...> — the register's parser on its own. It is the SINGLE parser for
# .claude/hooks/doc-lint-allow.yml, read by both guards, so what it accepts and rejects is
# asserted here rather than only through its callers.
al() {
  local root="${SHRINK_ROOT:-$SANDBOX}"
  set +e
  ( cd "$root" && env -i "PATH=$MIN_PATH" "HOME=$root" \
      python3 "$SCRIPT_DIR/allowlist.py" "$@" ) > "$OUT" 2> "$ERR"
  RC=$?
  set -e
}

# pd <tree> -- <postdownload args...>. Roots at the tree, like the real invocation: the audit
# resolves the repo from the working directory so it reads the register beside the pages it is
# auditing, not the repo's own.
pd() {
  local root="$1"; shift
  set +e
  ( cd "$root" && env -i "PATH=$MIN_PATH" "HOME=$root" \
      python3 "$SCRIPT_DIR/postdownload.py" "$@" ) > "$OUT" 2> "$ERR"
  RC=$?
  set -e
}

# write_allow <tree> — the register, body on stdin. Never committed in either sandbox, so a
# case that writes one removes it again (navreset does it for the orphan sandbox).
write_allow() {
  mkdir -p "$1/.claude/hooks"
  cat > "$1/.claude/hooks/doc-lint-allow.yml"
}

begin() { CURRENT="$1"; CASE_OK=1; }

problem() {
  [ "$CASE_OK" = "1" ] && printf 'FAIL: %s\n' "$CURRENT" >&2
  CASE_OK=0
  printf '      %s\n' "$1" >&2
}

end() {
  if [ "$CASE_OK" = "1" ]; then
    PASSES=$((PASSES + 1))
    printf 'ok   %s\n' "$CURRENT"
  else
    FAILURES=$((FAILURES + 1))
    printf '      --- stderr ---\n' >&2
    sed 's/^/      /' < "$ERR" >&2
    printf '      --------------\n' >&2
  fi
}

skip() {
  SKIPS=$((SKIPS + 1))
  printf 'SKIP %s (%s)\n' "$1" "$2"
}

want_rc() {
  [ "$RC" = "$1" ] || problem "expected exit $1, got $RC"
}

# Patterns are matched against stderr, because that is where doc-lint.sh contracts to put both
# failures and SKIP notices.
want_err() {
  grep -qF -- "$1" "$ERR" || problem "expected \"$1\" on stderr"
}

want_no_err() {
  grep -qF -- "$1" "$ERR" && problem "did NOT expect \"$1\" on stderr"
  return 0
}

want_out() {
  grep -qF -- "$1" "$OUT" || problem "expected \"$1\" on stdout"
}

want_empty_stdout() {
  [ -s "$OUT" ] && problem "expected empty stdout, got $(wc -c < "$OUT" | tr -d ' ') bytes"
  return 0
}

# --- run -------------------------------------------------------------------------------------
build_sandbox || { echo "doc-lint-test: could not build the sandbox" >&2; exit 2; }
build_navbox  || { echo "doc-lint-test: could not build the orphan sandbox" >&2; exit 2; }

echo "doc-lint-test: sandbox $SANDBOX"
echo "doc-lint-test: bash $BASH_VERSION, script under test $DOC_LINT"
echo

NOFRAG='DOC_LINT_SKIP_FRAGMENTS=1'

# ---- argument handling and the repo-root guard ----------------------------------------------

begin 'no arguments at all exits 0'
lint . - "$NOFRAG" --
want_rc 0
end

begin 'a non-Markdown argument is filtered out, exits 0'
lint . - "$NOFRAG" -- server/notes.txt
want_rc 0
end

begin 'a Markdown path that does not exist is filtered out, exits 0'
lint . - "$NOFRAG" -- server/absent.md
want_rc 0
end

begin 'wrong working directory is a config error, exits 2'
# From server/ there is no .codespellignore. The path must still resolve from that CWD, or the
# argument filter would empty the list and return 0 before the guard is ever reached.
lint server - "$NOFRAG" -- clean.md
want_rc 2
want_err 'must be run from the repo root'
end

begin 'a clean page passes every check, exits 0'
lint . - "$NOFRAG" -- server/clean.md
want_rc 0
want_no_err 'unresolvable include'
want_no_err 'gutted page'
end

# ---- GitBook include resolver (DOCS-6372; gated in CI by includecheck-pr.yml, DOCS-6586) -----
# These first cases go through doc-lint.sh, which is how the pre-commit hook reaches the
# resolver. The block below them drives includecheck.sh directly, which is how CI does.

begin 'a resolvable same-space include passes'
lint . - "$NOFRAG" -- server/ok-include.md
want_rc 0
end

begin 'a dead include fails with "unresolvable include"'
lint . - "$NOFRAG" -- server/dead-include.md
want_rc 1
want_err 'unresolvable include'
want_err '.gitbook/includes/nope.md'
end

begin 'a cross-space include fails with "cross-space include"'
lint . - "$NOFRAG" -- server/cross-space.md
want_rc 1
want_err 'cross-space include'
want_err 'reusable'   # the by-ID form the message tells the author to use instead
end

begin 'an https include target is not resolved on disk'
lint . - "$NOFRAG" -- server/remote-include.md
want_rc 0
end

begin 'dev-docs/ and .claude/ are exempt from the include resolver'
lint . - "$NOFRAG" -- dev-docs/exempt.md .claude/exempt.md
want_rc 0
want_no_err 'unresolvable include'
end

begin 'every include failure on one run is reported, not just the first'
lint . - "$NOFRAG" -- server/dead-include.md server/cross-space.md
want_rc 1
want_err 'unresolvable include'
want_err 'cross-space include'
end

# ---- includecheck.sh as its own entry point (DOCS-6586) --------------------------------------
# The resolver moved out of doc-lint.sh so that CI could run it WITHOUT the checks either side
# of it. That makes the script's own CLI a contract: includecheck-pr.yml depends on --stdin0
# reading the tree from `git ls-files -z`, and on exit 2 meaning "misconfigured workflow" rather
# than "the PR is fine".

begin 'includecheck.sh with no arguments is a usage error, not a silent pass'
inc . --
want_rc 2
want_err 'usage:'
end

begin 'a dead include found through --stdin0'
nul_list "$SANDBOX/.list" 'server/dead-include.md'
INC_STDIN="$SANDBOX/.list" inc . -- --stdin0
INC_STDIN=''
want_rc 1
want_err 'unresolvable include'
end

begin '--stdin0 does not split a path containing a space'
nul_list "$SANDBOX/.list" 'server/dead include with spaces.md'
INC_STDIN="$SANDBOX/.list" inc . -- --stdin0
INC_STDIN=''
want_rc 1
# The whole name, in one piece. Split on the space, each half would be a nonexistent path,
# get filtered out, and the run would pass green with nothing checked.
want_err 'server/dead include with spaces.md'
end

begin '--stdin0 on clean input reports the counts on stdout'
nul_list "$SANDBOX/.list" 'server/ok-include.md' 'server/clean.md'
INC_STDIN="$SANDBOX/.list" inc . -- --stdin0
INC_STDIN=''
want_rc 0
# A gate has to be able to prove it did something: "1 include across 2 files" and "0 includes
# across 0 files" are the same exit code and must not be the same output.
want_out '1 relative include(s) across 2 file(s)'
end

begin '--stdin0 on empty input says so rather than claiming a clean tree'
nul_list "$SANDBOX/.list"
INC_STDIN="$SANDBOX/.list" inc . -- --stdin0
INC_STDIN=''
want_rc 0
want_out 'no Markdown or HTML files'
end

begin '--stdin0 rejects extra arguments'
inc . -- --stdin0 server/clean.md
want_rc 2
want_err 'usage:'
end

begin 'a missing includecheck.sh fails doc-lint.sh — it is not a SKIP'
# Every other dependency doc-lint.sh delegates to is an external TOOL a contributor may
# legitimately not have, so those are SKIPs. This one is checked in beside it, so its absence
# is a broken checkout, and a check that cannot run must not report success. Exercised by
# copying doc-lint.sh somewhere with no sibling next to it.
mkdir -p "$SANDBOX/lonely"
cp "$DOC_LINT" "$SANDBOX/lonely/doc-lint.sh"
set +e
( cd "$SANDBOX" && env -i "PATH=$MIN_PATH" "HOME=$SANDBOX" "TMPDIR=${TMPDIR:-/tmp}" \
    DOC_LINT_SKIP_FRAGMENTS=1 \
    bash "$SANDBOX/lonely/doc-lint.sh" server/clean.md ) > "$OUT" 2> "$ERR"
RC=$?
set -e
want_rc 1
want_err 'cannot resolve GitBook includes'
want_err 'broken checkout'
end

# ---- relative links that leave their space (DOCS-7156; gated by crossspacecheck-pr.yml) ------
# Runs in the orphan sandbox, whose beta/listed.md carries a committed link into alpha.

begin 'crossspacecheck: a new relative link into another space fails'
printf '\nSee [Beta](../beta/listed.md#top).\n' >> "$NAVBOX/alpha/listed.md"
xsc new HEAD alpha/listed.md
want_rc 1
want_err 'alpha/listed.md:5: ../beta/listed.md#top'
want_err 'points into beta/'
want_err 'DOCS-7156'
navreset
end

begin 'crossspacecheck: a committed one is pre-existing, and check still lists it'
xsc new HEAD
want_rc 0
want_out 'no new relative links leave their space vs HEAD (1 pre-existing, unchanged'
want_out 'page(s) scanned'    # crossspacecheck-pr.yml asserts on this count
xsc check
want_rc 1
want_err 'beta/listed.md:3: ../alpha/listed.md'
navreset
end

begin 'crossspacecheck: href, src, content-ref url, and reference definitions are caught'
cat >> "$NAVBOX/alpha/listed.md" <<'EOF'

<a href="../beta/listed.md">Beta</a> <img src="../beta/pic.png">

{% content-ref url="../beta/listed.md" %}
[listed.md](../beta/listed.md)
{% endcontent-ref %}

[ref]: ../beta/listed.md
EOF
xsc new HEAD alpha/listed.md
want_rc 1
want_err 'crossspacecheck: 5 relative link(s) added'
navreset
end

begin 'crossspacecheck: code, aliases, same-space links, and URLs pass'
cat >> "$NAVBOX/alpha/listed.md" <<'EOF'

```markdown
[Beta](../beta/listed.md)
```

Inline `[Beta](../beta/listed.md)` is an example. [Server]({server}/x), [Nested](sub/nested-listed.md),
[Anchor](#top), and [Site](https://example.com/../beta/listed.md).
EOF
xsc new HEAD alpha/listed.md
want_rc 0
navreset
end

begin 'crossspacecheck: a space link ending in .md fails, in every form (DOCS-7195)'
cat >> "$NAVBOX/alpha/listed.md" <<'EOF'

[A]({server}/x/page.md) [B](%7Bserver%7D/x/page.md#anchor) [C]({beta}/README.md)
[D](https://app.gitbook.com/s/AbC123/x/page.MD) [E](https://app.gitbook.com/o/Org1/s/AbC123/x/page.md?q=1)

{% content-ref url="{server}/x/page.md" %}
[page](https://app.gitbook.com/s/AbC123/x/page)
{% endcontent-ref %}
EOF
xsc new HEAD alpha/listed.md
want_rc 1
want_err 'crossspacecheck: 6 space link(s) added whose path ends in .md'
want_err 'alpha/listed.md:5: %7Bserver%7D/x/page.md#anchor'
want_err 'DOCS-7195'
navreset
end

begin 'crossspacecheck: space links without .md, code, relative .md links, and URLs pass'
cat >> "$NAVBOX/alpha/listed.md" <<'EOF'

```markdown
[Example]({server}/x/page.md)
```

Inline `{server}/x/page.md` is an example. [A]({server}/x/page), [B](https://app.gitbook.com/s/AbC123/x/page#anchor),
[Nested](sub/nested-listed.md), and [Raw](https://github.com/example/repo/blob/main/README.md).
EOF
xsc new HEAD alpha/listed.md
want_rc 0
want_out 'no new space links end in .md vs HEAD (0 pre-existing, unchanged)'
navreset
end

begin 'doc-lint.sh fails when crossspacecheck.py reports a new .md space link'
printf '\nSee [Server]({server}/x/page.md).\n' >> "$NAVBOX/alpha/listed.md"
LINT_ROOT="$NAVBOX" lint . - "$NOFRAG" DOC_LINT_BASE=HEAD -- alpha/listed.md
LINT_ROOT=''
want_rc 1
want_err 'whose path ends in .md'
want_empty_stdout
navreset
end

begin 'doc-lint.sh fails when crossspacecheck.py reports a new cross-space link'
printf '\nSee [Beta](../beta/listed.md).\n' >> "$NAVBOX/alpha/listed.md"
LINT_ROOT="$NAVBOX" lint . - "$NOFRAG" DOC_LINT_BASE=HEAD -- alpha/listed.md
LINT_ROOT=''
want_rc 1
want_err 'points into beta/'
want_empty_stdout       # the clean line is swallowed; findings go to stderr
navreset
end

# ---- Mermaid edge-label contrast (DOCS-6630; gated in CI by mermaidcheck-pr.yml) -------------
# mermaidcheck.py is driven directly, the way mermaidcheck-pr.yml drives it, plus once through
# doc-lint.sh to prove the delegation. python3 is looked up on MIN_PATH like shrinkcheck's is.
MERMAIDCHECK="$SCRIPT_DIR/mermaidcheck.py"
MM_STDIN=''
mm() {
  set +e
  if [ -n "$MM_STDIN" ]; then
    ( cd "$SANDBOX" && env -i "PATH=$MIN_PATH" "HOME=$SANDBOX" \
        python3 "$MERMAIDCHECK" "$@" < "$MM_STDIN" ) > "$OUT" 2> "$ERR"
  else
    ( cd "$SANDBOX" && env -i "PATH=$MIN_PATH" "HOME=$SANDBOX" \
        python3 "$MERMAIDCHECK" "$@" < /dev/null ) > "$OUT" 2> "$ERR"
  fi
  RC=$?
  set -e
}

begin 'mermaidcheck.py with no arguments is a usage error, not a silent pass'
mm
want_rc 2
want_err 'usage:'
end

begin 'an edge-labelled flowchart with no fix fails'
mm server/mermaid/unfixed.md
want_rc 1
want_err 'no init directive'
want_err 'linkStyle default'
end

begin 'the house fix passes, and the summary counts what was checked'
mm server/mermaid/fixed.md
want_rc 0
want_out '1 edge-labelled flowchart(s) in 1 file(s); 0 failing'
end

begin 'the one-line directive first proposed on the ticket fails — it sets no text colour'
mm server/mermaid/ticket-variant.md
want_rc 1
want_err 'linkStyle default'
end

begin 'a fix whose colours miss 4.5:1 fails on the measured ratio'
mm server/mermaid/low-contrast.md
want_rc 1
want_err 'contrast 1.44:1'
end

begin 'no edge labels, labels inside node text, and non-flowcharts need nothing'
mm server/mermaid/unlabelled.md
want_rc 0
want_out '0 edge-labelled flowchart(s)'
end

begin 'a pipe label before a bracketed node is still a label (first-draft regression)'
mm server/mermaid/pipe-before-node.md
want_rc 1
want_err 'no init directive'
end

begin '--fix adds the house fix, and a second run is clean and changes nothing'
cp "$SANDBOX/server/mermaid/unfixed.md" "$SANDBOX/server/mermaid/tofix.md"
mm --fix server/mermaid/tofix.md
want_rc 0
cp "$SANDBOX/server/mermaid/tofix.md" "$SANDBOX/.tofix-once"
mm --fix server/mermaid/tofix.md
want_rc 0
want_out '0 failing; fixed 0 file(s)'
if ! cmp -s "$SANDBOX/server/mermaid/tofix.md" "$SANDBOX/.tofix-once"; then
  problem 'a second --fix run changed the file again'
fi
mm server/mermaid/tofix.md
want_rc 0
rm -f "$SANDBOX/server/mermaid/tofix.md" "$SANDBOX/.tofix-once"
end

begin 'mermaidcheck --stdin0 does not split a path containing a space'
nul_list "$SANDBOX/.list" 'server/mermaid/unfixed with spaces.md'
MM_STDIN="$SANDBOX/.list" mm --stdin0
MM_STDIN=''
want_rc 1
want_err 'server/mermaid/unfixed with spaces.md'
end

begin 'mermaidcheck --stdin0 on empty input says so rather than claiming a clean tree'
nul_list "$SANDBOX/.list"
MM_STDIN="$SANDBOX/.list" mm --stdin0
MM_STDIN=''
want_rc 0
want_out 'no Markdown files'
end

begin 'doc-lint.sh reaches mermaidcheck.py'
lint . - DOC_LINT_SKIP_FRAGMENTS=1 -- server/mermaid/unfixed.md
want_rc 1
want_err 'no init directive'
end

# ---- page descriptions (DOCS-6763; gated in CI by desccheck-pr.yml) ------------------------
# desccheck.py is driven directly, the way desccheck-pr.yml drives it, plus once through
# doc-lint.sh to prove the delegation.
DESCCHECK="$SCRIPT_DIR/desccheck.py"
DC_STDIN=''
dc() {
  set +e
  if [ -n "$DC_STDIN" ]; then
    ( cd "$SANDBOX" && env -i "PATH=$MIN_PATH" "HOME=$SANDBOX" \
        python3 "$DESCCHECK" "$@" < "$DC_STDIN" ) > "$OUT" 2> "$ERR"
  else
    ( cd "$SANDBOX" && env -i "PATH=$MIN_PATH" "HOME=$SANDBOX" \
        python3 "$DESCCHECK" "$@" < /dev/null ) > "$OUT" 2> "$ERR"
  fi
  RC=$?
  set -e
}

begin 'desccheck.py with no arguments is a usage error, not a silent pass'
dc
want_rc 2
want_err 'usage:'
end

begin 'a short plain description passes, and the summary counts what was checked'
dc server/desc/clean.md
want_rc 0
want_out '1 description(s) in 1 published file(s) (1 given, 0 exempt or not Markdown); 0 failing'
end

begin 'exactly 200 characters passes; 201 fails'
dc server/desc/exactly-200.md
want_rc 0
dc server/desc/long.md
want_rc 1
want_err '201 characters'
end

begin 'a blank line inside a folded description fails (the Exasolrouter shape)'
dc server/desc/blank-line.md
want_rc 1
want_err 'blank line inside the block scalar'
end

begin 'a backtick fails, because GitBook shows it literally'
dc server/desc/backtick.md
want_rc 1
want_err 'contains a backtick'
end

begin 'a description that repeats the H1 fails'
dc server/desc/title.md
want_rc 1
want_err 'repeats the page title'
end

begin 'angle brackets and ampersands pass: GitBook escapes them'
dc server/desc/angle.md
want_rc 0
end

begin 'agent-skills/ is exempt: SKILL.md descriptions are not page descriptions'
dc agent-skills/desc/SKILL.md
want_rc 0
want_out '(1 given, 1 exempt or not Markdown)'
end

begin 'desccheck --stdin0 does not split a path containing a space'
nul_list "$SANDBOX/.list" 'server/desc/long with spaces.md'
DC_STDIN="$SANDBOX/.list" dc --stdin0
DC_STDIN=''
want_rc 1
want_err 'server/desc/long with spaces.md'
end

begin 'desccheck --stdin0 on empty input reports zero given rather than claiming a clean set'
nul_list "$SANDBOX/.list"
DC_STDIN="$SANDBOX/.list" dc --stdin0
DC_STDIN=''
want_rc 0
want_out '(0 given,'
end

begin 'doc-lint.sh reaches desccheck.py'
lint . - DOC_LINT_SKIP_FRAGMENTS=1 -- server/desc/backtick.md
want_rc 1
want_err 'contains a backtick'
end

# ---- railroad-diagram dark-mode card (DOCS-6637; gated in CI by railroadcheck-pr.yml) --------
# railroadcheck.py is driven directly, the way railroadcheck-pr.yml drives it. The fixture is
# the smallest committed diagram as RR 2.6 emits it, before the card, so --fix is exercised on
# real generator output rather than a hand-made imitation.
RAILROADCHECK="$SCRIPT_DIR/railroadcheck.py"
RR_DIR="$SANDBOX/server/rr"
mkdir -p "$RR_DIR"
cat > "$RR_DIR/raw.svg" <<'SVG'
<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" width="227" height="37">
   <defs>
      <style type="text/css">
    .line                 {fill: none; stroke: #332900; stroke-width: 1;}
    .bold-line            {stroke: #141000; shape-rendering: crispEdges; stroke-width: 2;}
    .thin-line            {stroke: #1F1800; shape-rendering: crispEdges}
    .filled               {fill: #332900; stroke: none;}
    rect, circle, polygon {fill: #332900; stroke: #332900;}
  </style>
   </defs>
   <polygon points="9 17 1 13 1 21"/>
   <path class="line" d="m17 17 h2 m0 0 h10"/>
</svg>
SVG
sed 's|</defs>|</defs>\n   <rect width="100%" height="100%" fill="#ffffff"/>|' "$RR_DIR/raw.svg" \
  > "$RR_DIR/attr-fill.svg"
sed 's|</defs>|</defs>\n   <rect class="plate" width="100%" height="100%" style="fill: #666666; stroke: none"/>|' \
  "$RR_DIR/raw.svg" > "$RR_DIR/grey-card.svg"
RR_STDIN=''
rr() {
  set +e
  ( cd "$SANDBOX" && env -i "PATH=$MIN_PATH" "HOME=$SANDBOX" \
      python3 "$RAILROADCHECK" "$@" < "${RR_STDIN:-/dev/null}" ) > "$OUT" 2> "$ERR"
  RC=$?
  set -e
}

begin 'railroadcheck.py with no arguments is a usage error, not a silent pass'
rr
want_rc 2
want_err 'usage:'
end

begin 'a diagram straight from the generator fails'
rr server/rr/raw.svg
want_rc 1
want_err 'no background card'
end

begin 'the ticket-style fill= attribute fails — the generator CSS paints it dark brown'
rr server/rr/attr-fill.svg
want_rc 1
want_err 'no background card'
end

begin 'a card whose colour misses 3:1 against the connectors fails on the measured ratio'
rr server/rr/grey-card.svg
want_rc 1
want_err 'needs 3:1'
end

begin '--fix adds the card, grows the canvas by the padding, and a second run changes nothing'
cp "$RR_DIR/raw.svg" "$RR_DIR/tofix.svg"
rr --fix server/rr/tofix.svg
want_rc 0
want_out 'fixed 1 file(s)'
if ! grep -q 'width="243" height="53"' "$RR_DIR/tofix.svg"; then
  problem 'the canvas was not grown by 2 x 8px of padding'
fi
cp "$RR_DIR/tofix.svg" "$SANDBOX/.rr-once"
rr --fix server/rr/tofix.svg
want_rc 0
want_out '0 failing; fixed 0 file(s)'
if ! cmp -s "$RR_DIR/tofix.svg" "$SANDBOX/.rr-once"; then
  problem 'a second --fix run changed the file again'
fi
rr server/rr/tofix.svg
want_rc 0
rm -f "$SANDBOX/.rr-once"
end

begin 'railroadcheck --stdin0 does not split a path containing a space'
cp "$RR_DIR/raw.svg" "$RR_DIR/raw with spaces.svg"
nul_list "$SANDBOX/.list" 'server/rr/raw with spaces.svg' 'server/rr/tofix.svg'
RR_STDIN="$SANDBOX/.list" rr --stdin0
RR_STDIN=''
want_rc 1
want_err 'server/rr/raw with spaces.svg'
want_out '2 diagram(s); 1 failing'
end

begin 'railroadcheck --stdin0 on empty input says so rather than claiming a clean tree'
nul_list "$SANDBOX/.list"
RR_STDIN="$SANDBOX/.list" rr --stdin0
RR_STDIN=''
want_rc 0
want_out 'no SVG files'
end

# ---- orphaned pages / navcheck.py (DOCS-6567; fixtures added in DOCS-6586) -------------------
# Runs in the orphan sandbox (see build_navbox). Asserts the exit code AND the message, per
# DOCS-6471's rule that a gate whose wording is untested is a gate nobody can act on.

begin 'a new page with no nav entry is reported as newly orphaned'
printf '# Unlisted\n\nAdded without a nav entry.\n' > "$NAVBOX/alpha/unlisted-new.md"
nav -- new HEAD alpha/unlisted-new.md
want_rc 1
want_err 'but not listed in SUMMARY.md'
want_err 'alpha/unlisted-new.md'
want_err 'DOCS-6566'          # the message points at the case it exists for
navreset
end

begin 'the same new page, listed in SUMMARY.md, is not reported'
printf '# Unlisted\n\nAdded with a nav entry.\n' > "$NAVBOX/alpha/unlisted-new.md"
printf '* [Now Listed](unlisted-new.md)\n' >> "$NAVBOX/alpha/SUMMARY.md"
nav -- new HEAD alpha/unlisted-new.md
want_rc 0
want_out 'no newly orphaned pages'
navreset
end

begin 'a deleted nav entry with the page surviving is reported'
# The quieter direction: the file still works locally and only vanishes from the built site.
grep -v 'deleted-nav.md' "$NAVBOX/alpha/SUMMARY.md" > "$NAVBOX/alpha/.sm" \
  && mv "$NAVBOX/alpha/.sm" "$NAVBOX/alpha/SUMMARY.md"
nav -- new HEAD alpha/SUMMARY.md
want_rc 1
want_err 'alpha/deleted-nav.md'
navreset
end

begin 'DOC_LINT_ALLOW_ORPHAN naming the path acknowledges it, exits 0'
printf '# Unlisted\n\nDeliberate.\n' > "$NAVBOX/alpha/unlisted-new.md"
nav DOC_LINT_ALLOW_ORPHAN=alpha/unlisted-new.md -- new HEAD alpha/unlisted-new.md
want_rc 0
want_no_err 'but not listed in SUMMARY.md'
navreset
end

begin 'DOC_LINT_ALLOW_ORPHAN=all skips the check entirely, exits 0'
printf '# Unlisted\n\nDeliberate.\n' > "$NAVBOX/alpha/unlisted-new.md"
nav DOC_LINT_ALLOW_ORPHAN=all -- new HEAD alpha/unlisted-new.md
want_rc 0
navreset
end

begin 'a committed unlisted page is pre-existing, not newly orphaned'
# The 219-orphan backlog in miniature. This is the whole reason the gate is history-aware:
# absolute checking would fail every unrelated PR on breakage it did not introduce.
nav -- new HEAD alpha/listed.md
want_rc 0
want_out 'pre-existing, unchanged'
end

begin 'a file under .gitbook/ is not a page, so an unlisted one is not reported'
printf '# New Snippet\n\nIncluded, never nav-listed.\n' \
  > "$NAVBOX/alpha/.gitbook/includes/new-snippet.md"
nav -- new HEAD alpha/.gitbook/includes/new-snippet.md
want_rc 0
navreset
end

begin "a new space's own SUMMARY.md is not reported as an orphan"
mkdir -p "$NAVBOX/gamma"
printf '# Gamma\n\n* [Page](page.md)\n' > "$NAVBOX/gamma/SUMMARY.md"
printf '# Gamma Page\n\nListed.\n'      > "$NAVBOX/gamma/page.md"
nav -- new HEAD gamma/page.md
want_rc 0
want_no_err 'SUMMARY.md:'
navreset
end

begin 'a directory with no SUMMARY.md is not a space'
# What keeps dev-docs/, .claude/ and help-tables/ out without navcheck.py naming any of them.
# Note when mutation-testing this one: the requirement is enforced TWICE -- in all_spaces() and
# again in orphans_now() -- so breaking either alone leaves the case green. Both have to go
# before it fails, which is a property of the script, not a weakness of the fixture.
printf '# Loose\n\nNo SUMMARY.md beside me.\n' > "$NAVBOX/notaspace/new-page.md"
nav -- new HEAD notaspace/new-page.md
want_rc 0
want_no_err 'notaspace'
navreset
end

begin "an orphan in one space is not reported for another space's paths"
printf '# Unlisted\n\nIn alpha.\n' > "$NAVBOX/alpha/unlisted-new.md"
nav -- new HEAD beta/listed.md
want_rc 0
want_no_err 'alpha/unlisted-new.md'
navreset
end

begin 'an ignored stray page is not reported, but a genuinely new one is'
# The DOCS-6586 fixture for PR #1024's enumeration change. The base side is read with
# `git ls-tree`, so enumerating the working tree with os.walk compared a set that includes
# ignored litter against one that structurally cannot -- and a /graphify GRAPH_REPORT.md then
# reported as newly orphaned for whichever PR ran the gate next, irreproducibly, since CI runs
# on a clean checkout. `git ls-files --cached --others --exclude-standard` keeps the case the
# gate exists for and drops what .gitignore covers. Both halves are asserted: dropping the
# ignored file is worthless if it also drops the real finding.
mkdir -p "$NAVBOX/alpha/scratch"
printf '# Graph Report\n\n/graphify output.\n' > "$NAVBOX/alpha/scratch/GRAPH_REPORT.md"
printf '# Editor Litter\n\nnope.\n'            > "$NAVBOX/alpha/notes.tmp.md"
printf '# Real New Page\n\nUnlisted for real.\n' > "$NAVBOX/alpha/genuinely-new.md"
nav -- new HEAD alpha/genuinely-new.md
want_rc 1
want_err 'alpha/genuinely-new.md'
want_no_err 'GRAPH_REPORT.md'
want_no_err 'notes.tmp.md'
navreset
end

begin 'an unresolvable base revision SKIPs rather than failing'
printf '# Unlisted\n\nWould be a finding with a real base.\n' > "$NAVBOX/alpha/unlisted-new.md"
nav -- new refs/heads/no-such-branch alpha/unlisted-new.md
want_rc 0
want_err 'SKIPPED'
navreset
end

begin 'the new mode with no revision is a usage error, not a pass'
nav -- new
want_rc 2
want_err 'needs a revision'
end

begin 'an unknown mode is a usage error'
nav -- sideways HEAD
want_rc 2
want_err 'unknown mode'
end

begin 'the check mode reports the standing inventory, pre-existing orphans included'
# The triage mode, which is absolute where `new` is history-aware.
nav -- check alpha
want_rc 1
want_err 'alpha/preexisting-orphan.md'
end

begin 'the check mode honours DOC_LINT_ALLOW_ORPHAN=all'
nav DOC_LINT_ALLOW_ORPHAN=all -- check alpha
want_rc 0
end

# ---- published URL vs file path / urlcheck.py (DOCS-7069) ------------------------------------
# Runs in the orphan sandbox. Its alpha/SUMMARY.md lists sub/nested-listed.md at the top level, so
# that page publishes at /alpha/nested-listed while its file is in sub/: a committed mismatch,
# the backlog in miniature, which must stay quiet under `new`.

begin 'urlcheck: a committed mismatch is pre-existing, not new'
urlc -- new HEAD
want_rc 0
want_out 'no newly mismatched URLs vs HEAD (1 pre-existing, unchanged'
want_out 'page(s) scanned'    # urlcheck-pr.yml asserts on this count
navreset
end

begin 'urlcheck: check mode lists the committed mismatch with the path that would match'
urlc -- check
want_rc 1
want_err 'alpha/sub/nested-listed.md'
want_err 'publishes at /alpha/nested-listed'
want_err 'would match as alpha/nested-listed.md'
navreset
end

begin 'urlcheck: a page added under a group heading is newly mismatched'
printf '# Guide\n\nUnder a group.\n' > "$NAVBOX/alpha/guide.md"
printf '\n## Guides\n\n* [Guide](guide.md)\n' >> "$NAVBOX/alpha/SUMMARY.md"
urlc -- new HEAD alpha/guide.md
want_rc 1
want_err 'added, moved, or re-nested'
want_err 'publishes at /alpha/guides/guide'
want_err 'would match as alpha/guides/guide.md'
want_err 'DOCS-7069'
navreset
end

begin 'urlcheck: the same page filed where its URL points is not reported'
mkdir -p "$NAVBOX/alpha/guides"
printf '# Guide\n\nUnder a group.\n' > "$NAVBOX/alpha/guides/guide.md"
printf '\n## Guides\n\n* [Guide](guides/guide.md)\n' >> "$NAVBOX/alpha/SUMMARY.md"
urlc -- new HEAD alpha/guides/guide.md
want_rc 0
want_out 'no newly mismatched URLs'
navreset
end

begin 'urlcheck: re-nesting an untouched page under the home page is caught'
# The diff holds only SUMMARY.md. The first entry is the home page; GitBook publishes the pages
# nested under it under its slug -- readme/... for a README.md home, which is how DOCS-7069's
# first 12 pages went wrong. This fixture's home is listed.md, so its slug is `listed`.
printf '# Alpha\n\n* [Listed](listed.md)\n  * [Nav To Delete](deleted-nav.md)\n* [Nested](sub/nested-listed.md)\n' \
  > "$NAVBOX/alpha/SUMMARY.md"
urlc -- new HEAD alpha/SUMMARY.md
want_rc 1
want_err 'alpha/deleted-nav.md'
want_err 'publishes at /alpha/listed/deleted-nav'
want_no_err 'alpha/listed.md'  # the home page itself serves at the space root
navreset
end

begin 'urlcheck: a divider ends a group, an anchored entry is no place, case counts'
printf '# Upper\n' > "$NAVBOX/alpha/Upper.md"
printf '# After\n' > "$NAVBOX/alpha/after.md"
printf '\n## Group\n\n* [Link](deleted-nav.md#part)\n\n***\n\n* [After](after.md)\n* [Upper](Upper.md)\n' \
  >> "$NAVBOX/alpha/SUMMARY.md"
urlc -- new HEAD alpha/SUMMARY.md
want_rc 1
want_err 'alpha/Upper.md'       # GitBook lowercases the slug, so the file name mismatches
want_no_err 'alpha/after.md'    # after the divider, at the space root
want_no_err 'alpha/deleted-nav.md'  # its anchored entry is a link, not a second place
navreset
end

begin 'urlcheck: an entry with children wins over an earlier leaf entry for the same page'
mkdir -p "$NAVBOX/alpha/topic"
printf '# Topic\n' > "$NAVBOX/alpha/topic/README.md"
printf '# Child\n' > "$NAVBOX/alpha/topic/child.md"
printf '\n## Elsewhere\n\n* [Topic](topic/README.md)\n\n***\n\n* [Topic](topic/README.md)\n  * [Child](topic/child.md)\n' \
  >> "$NAVBOX/alpha/SUMMARY.md"
urlc -- new HEAD alpha/SUMMARY.md
want_rc 0
navreset
end

begin 'urlcheck: GridGain paths are not checked, and acknowledging one is stale'
# Left out until the GridGain docs team decides how to file their pages (DOCS-7069).
mkdir -p "$NAVBOX/gridgain-8"
printf '# GridGain 8\n\n* [Home](README.md)\n\n## Guides\n\n* [Guide](guide.md)\n' \
  > "$NAVBOX/gridgain-8/SUMMARY.md"
printf '# Home\n' > "$NAVBOX/gridgain-8/README.md"
printf '# Guide\n' > "$NAVBOX/gridgain-8/guide.md"
urlc -- new HEAD gridgain-8/guide.md
want_rc 0
want_out 'GridGain paths not checked'
printf 'url-path:\n  - path: gridgain-8/guide.md\n    reason: "not needed"\n' \
  > "$NAVBOX/.claude/hooks/doc-lint-allow.yml"
urlc -- new HEAD gridgain-8/guide.md
want_rc 1
want_err 'a GridGain page, which this check skips'
navreset
end

begin 'urlcheck: a url-path acknowledgment passes, and a stale one fails'
printf '# Guide\n\nSynced.\n' > "$NAVBOX/alpha/guide.md"
printf '\n## Guides\n\n* [Guide](guide.md)\n' >> "$NAVBOX/alpha/SUMMARY.md"
printf 'url-path:\n  - path: alpha/guide.md\n    reason: "synced; fixed upstream"\n' \
  > "$NAVBOX/.claude/hooks/doc-lint-allow.yml"
urlc -- new HEAD alpha/guide.md
want_rc 0
printf 'url-path:\n  - path: alpha/deleted-nav.md\n    reason: "no longer true"\n' \
  > "$NAVBOX/.claude/hooks/doc-lint-allow.yml"
urlc -- new HEAD alpha/deleted-nav.md
want_rc 1
want_err 'stale acknowledgment'
want_err 'now matches its URL'
navreset
end

begin 'urlcheck: DOC_LINT_ALLOW_URL_PATH acknowledges a path locally'
printf '# Guide\n' > "$NAVBOX/alpha/guide.md"
printf '\n## Guides\n\n* [Guide](guide.md)\n' >> "$NAVBOX/alpha/SUMMARY.md"
urlc DOC_LINT_ALLOW_URL_PATH=alpha/guide.md -- new HEAD alpha/guide.md
want_rc 0
navreset
end

begin 'doc-lint.sh fails when urlcheck.py reports a newly mismatched page'
printf '# Guide\n\nUnder a group.\n' > "$NAVBOX/alpha/guide.md"
printf '\n## Guides\n\n* [Guide](guide.md)\n' >> "$NAVBOX/alpha/SUMMARY.md"
LINT_ROOT="$NAVBOX" lint . - "$NOFRAG" DOC_LINT_BASE=HEAD -- alpha/guide.md
LINT_ROOT=''
want_rc 1
want_err 'publishes at /alpha/guides/guide'
want_empty_stdout       # urlcheck's clean line is swallowed; findings go to stderr
navreset
end

# ---- navcheck.py through doc-lint.sh (the delegation, not the checker) -----------------------

begin 'doc-lint.sh fails when navcheck.py reports a newly orphaned page'
printf '# Unlisted\n\nAdded without a nav entry.\n' > "$NAVBOX/alpha/unlisted-new.md"
LINT_ROOT="$NAVBOX" lint . - "$NOFRAG" DOC_LINT_BASE=HEAD -- alpha/unlisted-new.md
LINT_ROOT=''
want_rc 1
want_err 'but not listed in SUMMARY.md'
want_empty_stdout       # navcheck's clean line is swallowed; findings go to stderr
navreset
end

begin 'DOC_LINT_ALLOW_ORPHAN reaches navcheck.py through doc-lint.sh'
printf '# Unlisted\n\nDeliberate.\n' > "$NAVBOX/alpha/unlisted-new.md"
LINT_ROOT="$NAVBOX" lint . - "$NOFRAG" DOC_LINT_BASE=HEAD \
  DOC_LINT_ALLOW_ORPHAN=alpha/unlisted-new.md -- alpha/unlisted-new.md
LINT_ROOT=''
want_rc 0
want_no_err 'but not listed in SUMMARY.md'
navreset
end

begin 'a missing navcheck.py is a SKIP notice, exits 0'
# In the MAIN sandbox, which deliberately has no .claude/hooks/navcheck.py.
lint . - "$NOFRAG" DOC_LINT_BASE=HEAD -- server/clean.md
want_rc 0
want_err 'navcheck.py not found'
want_err 'orphan check SKIPPED'
end

begin 'a tree that is not a git work tree SKIPs the orphan check'
# doc-lint.sh needs a base revision, so outside a work tree the check cannot run -- and must
# say so rather than pass silently. The copy has to live OUTSIDE any repository: putting it
# under $NAVBOX (a git repo) does not test this branch at all, it tests the nested-repo one
# below, because git happily answers for the enclosing repo.
NOGIT="$(mktemp -d "${TMPDIR:-/tmp}/doclint-nogit.XXXXXX")"
( cd "$NAVBOX" && git archive HEAD ) | ( cd "$NOGIT" && tar xf - ) || problem 'archive failed'
LINT_ROOT="$NOGIT" lint . - "$NOFRAG" -- alpha/listed.md
LINT_ROOT=''
want_rc 0
want_err 'not a git work tree'
want_err 'orphan check SKIPPED'
rm -rf "$NOGIT"
end

begin 'a docs tree nested inside an unrelated repo SKIPs instead of reporting everything'
# Found by getting the fixture above wrong. doc-lint.sh's work-tree guard runs from the CWD
# while navcheck.py computes its own root from .codespellignore, so in a nested checkout the
# two disagree: git answers for the OUTER repo, `orphans_at` comes back empty, and every
# long-unlisted page is reported as NEWLY orphaned -- the history-awareness that keeps the
# 219-page backlog quiet collapses in the false-positive direction. Guarded in navcheck.py by
# comparing its root against `git rev-parse --show-toplevel`.
NESTED="$NAVBOX/nested"
mkdir -p "$NESTED"
( cd "$NAVBOX" && git archive HEAD ) | ( cd "$NESTED" && tar xf - ) || problem 'archive failed'
# preexisting-orphan.md has been unlisted since the base revision, so a correct run says
# nothing about it; an unguarded one calls it newly orphaned.
LINT_ROOT="$NESTED" lint . - "$NOFRAG" DOC_LINT_BASE=HEAD -- alpha/listed.md
LINT_ROOT=''
want_rc 0
want_err 'is not the top of its git repository'
want_no_err 'alpha/preexisting-orphan.md'
rm -rf "$NESTED"
end

# ---- the acknowledgment register (DOCS-6586) ------------------------------------------------
# The in-band form that unblocked the two CI gates: DOC_LINT_ALLOW_ORPHAN and
# DOC_LINT_ALLOW_SHRINK are environment variables, which no PR author can set from a branch, so
# the acknowledgment moved into a checked-in file a reviewer sees in the diff. allowlist.py is
# the only parser for it, and it accepts a strict subset of YAML precisely so that a
# half-understood entry cannot become an acknowledgment the reviewer can see and the gate
# cannot. Every rejection below therefore asserts the LINE NUMBER as well as the exit code --
# an error without one is unactionable in a file that may hold dozens of entries.

begin 'a well-formed register validates, and the counts are reported'
write_allow "$SANDBOX" <<'ALLOW'
# a comment, and a blank line, both of which are skipped
orphan:
  - path: server/hidden.md
    reason: "hidden until the beta ships — DOCS-1234"

shrink:
  - path: server/gutted.md
    reason: three of five children retired
ALLOW
al validate
want_rc 0
want_out '1 orphan entry, 1 shrink entry'
rm -f "$SANDBOX/.claude/hooks/doc-lint-allow.yml"
end

begin 'an absent register is zero entries, not an error'
# Fail-closed, and what keeps a partial checkout and both sandboxes working: nothing is
# acknowledged rather than everything.
al validate
want_rc 0
want_out '0 orphan entries, 0 shrink entries'
end

begin "the register refuses the word all, which would be a permanent repo-wide disable"
# The environment variables still take it, for a one-off local run. A checked-in `all` is a
# different thing entirely -- it turns the gate off for everyone, forever, in one line that
# reads like an acknowledgment.
write_allow "$SANDBOX" <<'ALLOW'
orphan:
  - path: all
    reason: "everything, forever"
ALLOW
al validate
want_rc 2
want_err 'line 2'
want_err 'not accepted in the allowlist file'
rm -f "$SANDBOX/.claude/hooks/doc-lint-allow.yml"
end

begin 'an entry with no reason is rejected'
# The reason is the whole point of a file over a flag; an entry without one is a silent
# exemption with better formatting.
write_allow "$SANDBOX" <<'ALLOW'
orphan:
  - path: server/hidden.md
ALLOW
al validate
want_rc 2
want_err 'line 2'
want_err "no \`reason\`"
rm -f "$SANDBOX/.claude/hooks/doc-lint-allow.yml"
end

begin 'a reason that YAML would read as a top-level key is rejected'
# A `reason` indented no deeper than its own `- ` is not part of the entry in YAML: Ruby's
# parser answers {"orphan"=>[{"path"=>...}], "reason"=>...}, so the entry carries NO reason
# while a reviewer sees the text sitting right under it in the diff. Accepting it would let the
# one rule this register exists to enforce be satisfied by something that is not structurally a
# reason (Daniel Bartholomew, review of PR #1100).
write_allow "$SANDBOX" <<'ALLOW'
orphan:
  - path: server/hidden.md
reason: "not indented under the entry"
ALLOW
al validate
want_rc 2
want_err 'line 3'
want_err 'must be indented deeper'
# The same text one column deeper than the `- ` is a real reason and validates.
write_allow "$SANDBOX" <<'ALLOW'
orphan:
  - path: server/hidden.md
   reason: "one column deeper is still part of the entry"
ALLOW
al validate
want_rc 0
rm -f "$SANDBOX/.claude/hooks/doc-lint-allow.yml"
end

begin 'a path that could never match is rejected'
# Absolute paths, `./` prefixes, `..` and backslashes all look like they cover a page while
# matching nothing, because both consumers compare against repo-relative posix paths.
write_allow "$SANDBOX" <<'ALLOW'
shrink:
  - path: /server/hidden.md
    reason: "absolute"
ALLOW
al validate
want_rc 2
want_err 'is absolute'
write_allow "$SANDBOX" <<'ALLOW'
shrink:
  - path: ./server/hidden.md
    reason: "not normalized"
ALLOW
al validate
want_rc 2
want_err 'not normalized'
rm -f "$SANDBOX/.claude/hooks/doc-lint-allow.yml"
end

begin 'a duplicate path, an unknown key, an unknown section and a tab are each rejected'
write_allow "$SANDBOX" <<'ALLOW'
orphan:
  - path: server/hidden.md
    reason: "one"
  - path: server/hidden.md
    reason: "two"
ALLOW
al validate
want_rc 2
want_err 'listed twice'
write_allow "$SANDBOX" <<'ALLOW'
orphan:
  - path: server/hidden.md
    reason: "one"
    ticket: DOCS-1234
ALLOW
al validate
want_rc 2
want_err 'unknown key'
write_allow "$SANDBOX" <<'ALLOW'
gutted:
  - path: server/hidden.md
    reason: "one"
ALLOW
al validate
want_rc 2
want_err 'unknown section'
printf 'orphan:\n\t- path: server/hidden.md\n\t  reason: "one"\n' \
  > "$SANDBOX/.claude/hooks/doc-lint-allow.yml"
al validate
want_rc 2
want_err 'tab indentation'
rm -f "$SANDBOX/.claude/hooks/doc-lint-allow.yml"
end

# ---- the register as the orphan gate's acknowledgment path ----------------------------------

begin 'a register entry acknowledges a newly orphaned page'
printf '# Hidden\n\nDeliberately unlisted.\n' > "$NAVBOX/alpha/hidden.md"
write_allow "$NAVBOX" <<'ALLOW'
orphan:
  - path: alpha/hidden.md
    reason: "hidden until the beta ships — DOCS-1234"
ALLOW
nav -- new HEAD alpha/hidden.md
want_rc 0
want_no_err 'but not listed in SUMMARY.md'
navreset
end

begin 'the register and DOC_LINT_ALLOW_ORPHAN are unioned, not exclusive'
# The environment variable keeps working for a local run; a case that only checked the file
# would not notice it had been dropped.
printf '# Hidden\n\nIn the register.\n' > "$NAVBOX/alpha/hidden.md"
printf '# Local\n\nIn the environment.\n' > "$NAVBOX/alpha/local-only.md"
write_allow "$NAVBOX" <<'ALLOW'
orphan:
  - path: alpha/hidden.md
    reason: "hidden until the beta ships"
ALLOW
nav DOC_LINT_ALLOW_ORPHAN=alpha/local-only.md -- new HEAD alpha/hidden.md alpha/local-only.md
want_rc 0
want_no_err 'but not listed in SUMMARY.md'
navreset
end

begin 'an acknowledgment whose page is now listed in SUMMARY.md is stale and fails'
# Daniel Bartholomew's condition on DOCS-6586's go-ahead: the register has to prune itself at
# the point someone forgets, rather than depending on an audit nobody remembers exists. A
# stale exemption is worse than none -- it covers a page no one has looked at since.
write_allow "$NAVBOX" <<'ALLOW'
orphan:
  - path: alpha/listed.md
    reason: "was unlisted once"
ALLOW
nav -- new HEAD alpha/listed.md
want_rc 1
want_err 'stale acknowledgment'
want_err 'now listed in alpha/SUMMARY.md'
navreset
end

begin 'an acknowledgment whose page is gone is stale, as is one that names no page at all'
write_allow "$NAVBOX" <<'ALLOW'
orphan:
  - path: alpha/never-existed.md
    reason: "deleted three campaigns ago"
  - path: notaspace/page.md
    reason: "not in a space, so the gate would never have reported it"
ALLOW
nav -- new HEAD alpha/listed.md
want_rc 1
want_err 'no such file'
want_err 'not a nav-listable page in any space'
navreset
end

begin 'the stale audit runs even under DOC_LINT_ALLOW_ORPHAN=all'
# `all` turns off the FINDINGS, not the register's own integrity: a stale entry is a defect in
# the file rather than a claim about a page, so no scope and no local hatch may hide it.
write_allow "$NAVBOX" <<'ALLOW'
orphan:
  - path: alpha/never-existed.md
    reason: "gone"
ALLOW
nav DOC_LINT_ALLOW_ORPHAN=all -- new HEAD alpha/listed.md
want_rc 1
want_err 'stale acknowledgment'
navreset
end

begin 'a malformed register fails the gate rather than being read as empty'
# Reading a broken register as an empty one would fail a PR that HAD acknowledged its finding
# correctly, leaving the author a valid-looking entry in the diff and a red gate with no
# explanation. Exit 2, not 1: this is the file's fault, not the pages'.
write_allow "$NAVBOX" <<'ALLOW'
orphan:
  - path: alpha/hidden.md
ALLOW
nav -- new HEAD alpha/listed.md
want_rc 2
want_err 'is malformed'
navreset
end

begin 'the stale mode on its own reports a clean register'
nav -- stale
want_rc 0
want_out 'none stale'
end

begin 'a missing allowlist.py is a broken checkout, not a missing tool'
# The distinction PR #1027 drew for includecheck.sh: every other dependency doc-lint delegates
# to is an external TOOL a contributor may legitimately not have, so its absence is a SKIP.
# allowlist.py ships beside navcheck.py, so its absence means a check that cannot read its
# acknowledgments -- which must not report success.
mv "$NAVBOX/.claude/hooks/allowlist.py" "$NAVBOX/allowlist.py.away"
nav -- new HEAD alpha/listed.md
want_rc 2
want_err 'broken checkout'
mv "$NAVBOX/allowlist.py.away" "$NAVBOX/.claude/hooks/allowlist.py"
navreset
end

begin "the clean line carries the page count navcheck-pr.yml asserts on"
# "scanned 9,491 pages, none newly orphaned" and "scanned nothing at all" are the same exit
# code, so the workflow reads this count and requires it to be nonzero. If the line ever
# changes shape, this case and that assertion have to move together.
nav -- new HEAD alpha/listed.md
want_rc 0
want_out 'page(s) scanned'
end

begin 'the register reaches navcheck.py through doc-lint.sh too'
# Not just through the CI entry point: the local hook has to honour a checked-in
# acknowledgment, or a contributor sees a finding CI does not report.
printf '# Hidden\n\nDeliberately unlisted.\n' > "$NAVBOX/alpha/hidden.md"
write_allow "$NAVBOX" <<'ALLOW'
orphan:
  - path: alpha/hidden.md
    reason: "hidden until the beta ships"
ALLOW
LINT_ROOT="$NAVBOX" lint . - "$NOFRAG" DOC_LINT_BASE=HEAD -- alpha/hidden.md
LINT_ROOT=''
want_rc 0
want_no_err 'but not listed in SUMMARY.md'
navreset
end

# ---- net line-loss guard (DOCS-6470 / DOCS-6442; gated by shrinkcheck-pr.yml) ---------------

begin 'a gutted page fails with "possible gutted page"'
lint . - "$NOFRAG" DOC_LINT_BASE=HEAD -- server/gutted.md
want_rc 1
want_err 'possible gutted page'
want_err 'server/gutted.md'
end

begin 'DOC_LINT_ALLOW_SHRINK naming the path acknowledges it, exits 0'
lint . - "$NOFRAG" DOC_LINT_BASE=HEAD DOC_LINT_ALLOW_SHRINK=server/gutted.md -- server/gutted.md
want_rc 0
want_no_err 'possible gutted page'
end

begin 'DOC_LINT_ALLOW_SHRINK=all skips the guard entirely, exits 0'
lint . - "$NOFRAG" DOC_LINT_BASE=HEAD DOC_LINT_ALLOW_SHRINK=all -- server/gutted.md
want_rc 0
want_no_err 'possible gutted page'
end

begin 'a comma-separated DOC_LINT_ALLOW_SHRINK list is accepted'
lint . - "$NOFRAG" DOC_LINT_BASE=HEAD \
     DOC_LINT_ALLOW_SHRINK=server/other.md,server/gutted.md -- server/gutted.md
want_rc 0
want_no_err 'possible gutted page'
end

begin 'a file absent from the base revision has nothing to have lost, exits 0'
lint . - "$NOFRAG" DOC_LINT_BASE=HEAD -- server/brand-new.md
want_rc 0
want_no_err 'possible gutted page'
end

begin 'a pre-image under DOC_LINT_SHRINK_FLOOR is not considered'
lint . - "$NOFRAG" DOC_LINT_BASE=HEAD -- server/tiny.md
want_rc 0
want_no_err 'possible gutted page'
end

begin 'a net loss under DOC_LINT_SHRINK_MIN is not flagged'
# 40 lines -> 22: 45% of the pre-image, which is over DOC_LINT_SHRINK_PCT. Only the absolute
# floor of 20 net lines keeps this green, so it isolates that knob.
lint . - "$NOFRAG" DOC_LINT_BASE=HEAD -- server/small-loss.md
want_rc 0
want_no_err 'possible gutted page'
end

begin 'a net loss under DOC_LINT_SHRINK_PCT is not flagged'
# 100 lines -> 74: 26 net lines, over DOC_LINT_SHRINK_MIN, so only the percentage keeps it green.
lint . - "$NOFRAG" DOC_LINT_BASE=HEAD -- server/modest.md
want_rc 0
want_no_err 'possible gutted page'
end

begin 'lowering DOC_LINT_SHRINK_PCT flags the same modest loss'
# The mirror of the case above: proves the threshold is really read from the environment rather
# than the guard happening to be inert on this fixture.
lint . - "$NOFRAG" DOC_LINT_BASE=HEAD DOC_LINT_SHRINK_PCT=10 -- server/modest.md
want_rc 1
want_err 'possible gutted page'
end

begin 'an unresolvable DOC_LINT_BASE disables the history-aware checks rather than failing'
lint . - "$NOFRAG" DOC_LINT_BASE=refs/heads/no-such-branch -- server/gutted.md
want_rc 0
want_no_err 'possible gutted page'
end

# ---- shrinkcheck.py as its own entry point (DOCS-6586) --------------------------------------
# The cases above reach the guard through doc-lint.sh, which is how the pre-commit hook does it.
# These drive the script directly, which is how shrinkcheck-pr.yml does it -- so its argument
# handling, its --stdin0 mode, its counts line and its exit codes are asserted as the public
# surface they now are, exactly as PR #1027 did for includecheck.sh.

begin 'a gutted page fails through shrinkcheck.py directly'
shrink -- --base HEAD server/gutted.md
want_rc 1
want_err 'possible gutted page'
want_err 'server/gutted.md'
end

begin 'the counts line goes to stdout and names what the script received'
# The contract two callers depend on: doc-lint.sh swallows stdout (so findings must be on
# stderr), and shrinkcheck-pr.yml reads the received count back and requires it to equal the
# number of changed paths it fed. "Compared 40 files, none gutted" and "was handed nothing at
# all" are otherwise the same exit code.
shrink -- --base HEAD server/clean.md
want_rc 0
want_out '1 given'
want_out 'compared against HEAD'
end

begin '--stdin0 survives a path containing a space'
# The whole reason for NUL-delimiting rather than xargs. A space is the cheapest proof the path
# did not split into two arguments -- and xargs is also why this takes stdin at all: this repo
# is ~9,700 tracked paths, over ARG_MAX, and xargs would split the run into batches that each
# return their own status, so findings in an earlier batch could still exit 0.
nul_list "$SANDBOX/.stdin" 'server/gutted with spaces.md' 'server/clean.md'
SHRINK_STDIN="$SANDBOX/.stdin"
shrink -- --base HEAD --stdin0
SHRINK_STDIN=''
want_rc 1
want_err 'gutted with spaces.md'
want_out '2 given'
end

begin '--stdin0 together with file arguments is a usage error, not a silent half-check'
SHRINK_STDIN="$SANDBOX/.stdin"
shrink -- --base HEAD --stdin0 server/gutted.md
SHRINK_STDIN=''
want_rc 2
want_err 'takes the paths on stdin'
end

begin 'an unknown option and a bare --base are usage errors'
shrink -- --sideways server/gutted.md
want_rc 2
want_err 'unknown option'
shrink -- --base
want_rc 2
want_err 'needs a revision'
end

begin 'a register entry acknowledges the shrink'
write_allow "$SANDBOX" <<'ALLOW'
shrink:
  - path: server/gutted.md
    reason: "three of five children retired — DOCS-5976"
ALLOW
shrink -- --base HEAD server/gutted.md
want_rc 0
want_no_err 'possible gutted page'
want_out '1 acknowledged'
rm -f "$SANDBOX/.claude/hooks/doc-lint-allow.yml"
end

begin 'the register reaches shrinkcheck.py through doc-lint.sh too'
write_allow "$SANDBOX" <<'ALLOW'
shrink:
  - path: server/gutted.md
    reason: "three of five children retired — DOCS-5976"
ALLOW
lint . - "$NOFRAG" DOC_LINT_BASE=HEAD -- server/gutted.md
want_rc 0
want_no_err 'possible gutted page'
rm -f "$SANDBOX/.claude/hooks/doc-lint-allow.yml"
end

begin 'a stale shrink entry fails on its own, and even under DOC_LINT_ALLOW_SHRINK=all'
# The shrink half can only self-prune this far: there is no "un-shrink" signal, so an entry
# whose page has since regrown still needs an occasional manual pass. An entry whose page is
# GONE, though, cannot apply to anything and is caught here.
write_allow "$SANDBOX" <<'ALLOW'
shrink:
  - path: server/never-existed.md
    reason: "deleted three campaigns ago"
ALLOW
shrink -- --base HEAD server/clean.md
want_rc 1
want_err 'stale allowlist entry'
want_err 'no such file'
shrink DOC_LINT_ALLOW_SHRINK=all -- --base HEAD server/clean.md
want_rc 1
want_err 'stale allowlist entry'
rm -f "$SANDBOX/.claude/hooks/doc-lint-allow.yml"
end

begin 'a malformed register fails shrinkcheck rather than being read as empty'
write_allow "$SANDBOX" <<'ALLOW'
shrink:
  - path: server/gutted.md
ALLOW
shrink -- --base HEAD server/gutted.md
want_rc 2
want_err 'is malformed'
rm -f "$SANDBOX/.claude/hooks/doc-lint-allow.yml"
end

begin 'a missing allowlist.py is a broken checkout for shrinkcheck too'
mv "$NAVBOX/.claude/hooks/allowlist.py" "$NAVBOX/allowlist.py.away"
SHRINK_ROOT="$NAVBOX" SHRINK_SCRIPT="$NAVBOX/.claude/hooks/shrinkcheck.py" \
  shrink -- --base HEAD alpha/listed.md
SHRINK_ROOT=''; SHRINK_SCRIPT=''
want_rc 2
want_err 'broken checkout'
mv "$NAVBOX/allowlist.py.away" "$NAVBOX/.claude/hooks/allowlist.py"
end

begin 'an unresolvable base and a tree with no git are SKIPs, not failures'
# Never block a local commit over a missing baseline. Both callers that must not tolerate a
# missing base assert it themselves before invoking -- shrinkcheck-pr.yml does it in its own
# step, exactly as fragcheck-pr.yml does, because a SKIP here returns 0.
shrink -- --base refs/heads/no-such-branch server/gutted.md
want_rc 0
want_err 'SKIPPED'
want_no_err 'possible gutted page'
NOGIT2="$(mktemp -d "${TMPDIR:-/tmp}/doclint-nogit2.XXXXXX")"
( cd "$SANDBOX" && git archive HEAD ) | ( cd "$NOGIT2" && tar xf - ) || problem 'archive failed'
SHRINK_ROOT="$NOGIT2" shrink -- --base HEAD server/gutted.md
SHRINK_ROOT=''
want_rc 0
want_err 'SKIPPED'
rm -rf "$NOGIT2"
end

begin 'a run from a subdirectory measures the file it was named, not a same-named one at the root'
# The paths arrive CWD-relative and are read root-relative, so before DOCS-6586's review fix a
# run from server/ measured a DIFFERENT file of the same relative name -- and reported a
# confident "0 possibly gutted" for it. Not reachable from either caller (CI and pre-commit.sh
# both run from the root), but the workflow asserts `given` and `eligible`, never `compared`, so
# nothing else in this PR would have caught it (Daniel Bartholomew, review of PR #1100).
SHRINK_ROOT="$SANDBOX/server" shrink -- --base HEAD gutted.md
SHRINK_ROOT=''
want_rc 1
want_err 'possible gutted page'
want_err 'server/gutted.md'
want_out '1 file(s) compared'
end

begin 'a path outside the repository is a usage error, not something measured'
# `root` comes from the FIRST path, so this is the mixed list: one path in the repo and one
# outside it, which has no pre-image in that object store to be measured against. Exiting 2
# beats measuring the in-repo half and reporting a count that covers less than it was given.
printf '# Outside\n' > "${TMPDIR:-/tmp}/doclint-outside.md"
shrink -- --base HEAD server/clean.md "${TMPDIR:-/tmp}/doclint-outside.md"
want_rc 2
want_err 'is outside'
want_empty_stdout
rm -f "${TMPDIR:-/tmp}/doclint-outside.md"
end

begin 'a stale entry is reported even when the base revision cannot be resolved'
# A stale entry is a file-existence test that needs no git at all, so a missing base must not
# hide it -- navcheck.py audits its own section before the same guards. The measurement still
# SKIPs, and the exit code is the audit's (Daniel Bartholomew, review of PR #1100).
write_allow "$SANDBOX" <<'ALLOW'
shrink:
  - path: server/never-existed.md
    reason: "deleted three campaigns ago"
ALLOW
shrink -- --base refs/heads/no-such-branch server/clean.md
want_rc 1
want_err 'stale allowlist entry'
want_err 'SKIPPED'
rm -f "$SANDBOX/.claude/hooks/doc-lint-allow.yml"
end

begin 'git missing from PATH is a SKIP, not a traceback'
# The guard reads its pre-image out of the object store, so with no git there is no base to
# compare against -- the same SKIP the header contracts for a tree with no git. Before the fix
# git() raised an uncaught FileNotFoundError and the script exited 1, which reads as a finding.
NOGITBIN="$(mktemp -d "${TMPDIR:-/tmp}/doclint-nogitbin.XXXXXX")"
ln -s "$(command -v python3)" "$NOGITBIN/python3"
shrink "PATH=$NOGITBIN" -- --base HEAD server/gutted.md
want_rc 0
want_err 'SKIPPED'
want_no_err 'Traceback'
want_no_err 'possible gutted page'
rm -rf "$NOGITBIN"
end

# ---- paired version includes (DOCS-6734) -----------------------------------------------------

begin 'a tree with no includes directories SKIPs the version-include check'
# The root sandbox has neither release-notes/.gitbook/includes/ nor platform/.gitbook/includes/,
# which is what doc-lint-test's own tree looks like to a tree-wide check. A SKIP rather than a
# failure, so the suite is not blocked by subject matter that is simply absent; versioncheck-pr.yml
# refuses to accept this same SKIP as a pass, which is where the vacuity risk is answered.
lint . - -- server/clean.md
want_rc 0
want_err 'not a docs checkout'
end

begin 'a disagreeing version-include pair fails through doc-lint.sh'
# vc/ is a mini-repo whose latest-c says 3.4.11 while its most-recent-c still says 3.4.9 -- the
# bump-one-forget-the-other mistake the check exists for. Note the file argument is irrelevant:
# the check takes no file list, so naming a clean page still surfaces the pair.
lint vc - -- clean.md
want_rc 1
want_err 'paired includes disagree'
want_err '3.4.11'
want_err '3.4.9'
want_no_err 'stale exemption'
end

# ---- the no-standalone register (DOCS-6734) --------------------------------------------------

begin 'a no-standalone entry whose release has no Post Download page is accepted'
write_allow "$SANDBOX/pd" <<'ALLOW'
no-standalone:
  - path: release-notes/connectors/c/3.4/3.4.10.md
    reason: "shipped only inside Server; 3.4.11 is the standalone — DOCS-6732"
ALLOW
pd "$SANDBOX/pd" audit
want_rc 0
want_out '1 no-standalone entry and 0 pending-postdownload entries audited, 0 stale'
end

begin 'an entry whose release has since gained a Post Download page is stale'
# The self-pruning direction the shrink section cannot have: "no standalone package" stops being
# true the moment the page exists, and the entry must go with it.
: > "$SANDBOX/pd/platform/post-download/mariadb-connector-c-3.4.10.md"
pd "$SANDBOX/pd" audit
want_rc 1
want_err 'stale entry'
want_err 'mariadb-connector-c-3.4.10.md'
rm -f "$SANDBOX/pd/platform/post-download/mariadb-connector-c-3.4.10.md"
end

begin 'an entry whose page is gone is stale'
mv "$SANDBOX/pd/release-notes/connectors/c/3.4/3.4.10.md" "$SANDBOX/pd/moved.md"
pd "$SANDBOX/pd" audit
want_rc 1
want_err 'acknowledges a page that no'
mv "$SANDBOX/pd/moved.md" "$SANDBOX/pd/release-notes/connectors/c/3.4/3.4.10.md"
end

begin 'an entry naming a changelog exempts nothing and is rejected'
write_allow "$SANDBOX/pd" <<'ALLOW'
no-standalone:
  - path: release-notes/connectors/c/changelogs/3.4/3.4.10.md
    reason: "wrong target"
ALLOW
pd "$SANDBOX/pd" audit
want_rc 1
want_err 'not a release page'
end

begin 'the naming map resolves each space spelling of a product'
pd "$SANDBOX/pd" path release-notes/connectors/java/3.5/3.5.10.md
want_rc 0
want_out 'platform/post-download/mariadb-connector-j-3.5.10.md'
pd "$SANDBOX/pd" path release-notes/community-server/11.8/11.8.9.md
want_rc 0
want_out 'platform/post-download/mariadb-server-11.8.9.md'
# c++ has no Post Download pages at all, and longest-prefix matching must not read it as `c`.
pd "$SANDBOX/pd" path 'release-notes/connectors/c++/1.1/1.1.8.md'
want_rc 0
want_out 'none'
end

begin 'a stale no-standalone entry fails through doc-lint.sh too'
write_allow "$SANDBOX/pd" <<'ALLOW'
no-standalone:
  - path: release-notes/connectors/c/3.4/3.4.10.md
    reason: "shipped only inside Server — DOCS-6732"
ALLOW
: > "$SANDBOX/pd/platform/post-download/mariadb-connector-c-3.4.10.md"
lint pd - "$NOFRAG" -- clean.md
want_rc 1
want_err 'stale entry'
rm -f "$SANDBOX/pd/platform/post-download/mariadb-connector-c-3.4.10.md"
rm -f "$SANDBOX/pd/.claude/hooks/doc-lint-allow.yml"
end

# ---- the new-page gate (DOCS-6408) -----------------------------------------------------------
# Each case adds its pages to the working tree, untracked, against the fixture commit as base,
# and removes them again so the next case starts from the same tree.

PD_NEW="$SANDBOX/pd/release-notes/connectors/c/3.4/3.4.11.md"
pd_new_page() {
  printf -- '---\ndescription: Connector/C 3.4.11 release notes.\n---\n\n# Connector/C 3.4.11\n' > "$PD_NEW"
}
pd_clean() {
  rm -f "$PD_NEW" "$SANDBOX/pd/platform/post-download/mariadb-connector-c-3.4.11.md" \
        "$SANDBOX/pd/platform/SUMMARY.md" "$SANDBOX/pd/.claude/hooks/doc-lint-allow.yml" \
        "$SANDBOX/pd/release-notes/connectors/c/changelogs/3.4/3.4.11.md"
  rm -rf "$SANDBOX/pd/release-notes/connectors/c++"
}

begin 'a new release page with no Post Download page fails the new-page gate'
pd_new_page
pd "$SANDBOX/pd" new HEAD
want_rc 1
want_err 'missing Post Download page'
want_err 'mariadb-connector-c-3.4.11.md'
want_err 'pending-postdownload'
want_err 'no-standalone'
want_out '1 new release page checked'
pd_clean
end

begin 'a Post Download page that platform/SUMMARY.md does not link fails the gate'
pd_new_page
: > "$SANDBOX/pd/platform/post-download/mariadb-connector-c-3.4.11.md"
printf '# Table of contents\n\n* [Post Download](post-download/README.md)\n' > "$SANDBOX/pd/platform/SUMMARY.md"
pd "$SANDBOX/pd" new HEAD
want_rc 1
want_err 'not in the nav'
pd_clean
end

begin 'a new release page with its page and nav entry passes the gate'
pd_new_page
: > "$SANDBOX/pd/platform/post-download/mariadb-connector-c-3.4.11.md"
printf '# Table of contents\n\n* [Post Download](post-download/README.md)\n  * [Connector/C 3.4.11](post-download/mariadb-connector-c-3.4.11.md)\n' \
  > "$SANDBOX/pd/platform/SUMMARY.md"
pd "$SANDBOX/pd" new HEAD
want_rc 0
want_out '1 new release page checked'
want_out '0 without a Post Download page'
pd_clean
end

begin 'a no-standalone entry satisfies the gate for a new release page'
pd_new_page
write_allow "$SANDBOX/pd" <<'ALLOW'
no-standalone:
  - path: release-notes/connectors/c/3.4/3.4.11.md
    reason: "shipped only inside Server — DOCS-6408 fixture"
ALLOW
pd "$SANDBOX/pd" new HEAD
want_rc 0
want_out '1 new release page checked'
pd_clean
end

begin '--advisory rewords the findings for the docs team without changing the exit code'
# A fork PR's author cannot be asked to write platform pages, so postdownload-pr.yml demotes the
# gate to a warning there. The script's half is only the wording: same finding, same exit 1, but
# addressed to the team rather than telling the contributor to "add it in this PR".
pd_new_page
pd "$SANDBOX/pd" new HEAD --advisory
want_rc 1
want_err 'Post Download page owed'
want_err 'docs-team member'
want_no_err 'in this PR'
want_out '1 new release page checked'
: > "$SANDBOX/pd/platform/post-download/mariadb-connector-c-3.4.11.md"
printf '# Table of contents\n\n* [Post Download](post-download/README.md)\n' > "$SANDBOX/pd/platform/SUMMARY.md"
pd "$SANDBOX/pd" new HEAD --advisory
want_rc 1
want_err 'not in the nav'
want_err 'docs-team member adds the entry'
pd_clean
end

begin 'a changelog and a product with no Post Download pages are not gated'
mkdir -p "$SANDBOX/pd/release-notes/connectors/c++/1.1"
printf '# Connector/C++ 1.1.9\n' > "$SANDBOX/pd/release-notes/connectors/c++/1.1/1.1.9.md"
printf '# Connector/C 3.4.11 Changelog\n' > "$SANDBOX/pd/release-notes/connectors/c/changelogs/3.4/3.4.11.md"
pd "$SANDBOX/pd" new HEAD
want_rc 0
want_out '0 new release pages checked'
pd_clean
end

begin 'file arguments scope the new-page gate'
pd_new_page
pd "$SANDBOX/pd" new HEAD clean.md
want_rc 0
want_out '0 new release pages checked'
pd_clean
end

begin 'a ./ or absolute file argument still scopes the gate to that page'
# The scope used to be compared as spelled, so either form matched no page and the gate passed
# having checked nothing. CI passes no file list, but docs-check passes whatever it is given.
pd_new_page
pd "$SANDBOX/pd" new HEAD ./release-notes/connectors/c/3.4/3.4.11.md
want_rc 1
want_out '1 new release page checked'
want_err 'missing Post Download page'
pd "$SANDBOX/pd" new HEAD "$PD_NEW"
want_rc 1
want_out '1 new release page checked'
want_err 'missing Post Download page'
pd_clean
end

begin 'an unresolvable base revision SKIPs the new-page gate'
pd_new_page
pd "$SANDBOX/pd" new refs/heads/no-such-branch
want_rc 0
want_err 'not found'
want_err 'SKIPPED'
pd_clean
end

begin 'a nested tree SKIPs the new-page gate rather than calling every page new'
# $SANDBOX/pd/sub is not the top of any repo of its own: git answers for pd/, which has never
# heard of the pages, so without the guard every release page here would read as added.
mkdir -p "$SANDBOX/pd/sub/platform/post-download" "$SANDBOX/pd/sub/release-notes/connectors/c/3.4"
: > "$SANDBOX/pd/sub/.codespellignore"
printf '# x\n' > "$SANDBOX/pd/sub/release-notes/connectors/c/3.4/3.4.10.md"
pd "$SANDBOX/pd/sub" new HEAD
want_rc 0
want_err 'not the top of its git repository'
rm -rf "$SANDBOX/pd/sub"
end

begin 'the new-page gate runs through doc-lint.sh'
pd_new_page
lint pd - "$NOFRAG" DOC_LINT_BASE=HEAD -- release-notes/connectors/c/3.4/3.4.11.md
want_rc 1
want_err 'missing Post Download page'
pd_clean
end

begin 'a tree with no post-download directory SKIPs the register audit'
pd "$SANDBOX" audit
want_rc 0
want_err 'not a docs checkout'
end

# ---- the pending-postdownload register (DOCS-6962) -------------------------------------------
# Step 1 of the two-step order: the release notes PR adds a pending entry, and the gate passes
# without the Post Download page. Step 2 adds the page and must remove the entry, or the audit
# fails. A step 2 that never happens is what `pending` reports, dated by the committing commit.

begin 'a pending-postdownload entry satisfies the gate for a new release page'
pd_new_page
write_allow "$SANDBOX/pd" <<'ALLOW'
pending-postdownload:
  - path: release-notes/connectors/c/3.4/3.4.11.md
    reason: "Post Download page follows once these notes are live — DOCS-6962 fixture"
ALLOW
pd "$SANDBOX/pd" new HEAD
want_rc 0
want_out '1 new release page checked'
want_out '0 without a Post Download page, 1 pending'
want_err 'pending — release-notes/connectors/c/3.4/3.4.11.md'
pd_clean
end

begin 'a pending entry whose release has no Post Download page yet is accepted by the audit'
write_allow "$SANDBOX/pd" <<'ALLOW'
pending-postdownload:
  - path: release-notes/connectors/c/3.4/3.4.10.md
    reason: "DOCS-6962 fixture"
ALLOW
pd "$SANDBOX/pd" audit
want_rc 0
want_out '0 no-standalone entries and 1 pending-postdownload entry audited, 0 stale'
end

begin 'a pending entry whose Post Download page now exists is stale'
# Step 2 added the page but kept the entry: the audit is what makes it go.
: > "$SANDBOX/pd/platform/post-download/mariadb-connector-c-3.4.10.md"
pd "$SANDBOX/pd" audit
want_rc 1
want_err 'stale entry'
want_err 'removes the entry'
want_out '1 pending-postdownload entry audited, 1 stale'
rm -f "$SANDBOX/pd/platform/post-download/mariadb-connector-c-3.4.10.md"
end

begin 'a pending entry whose page is gone is stale'
mv "$SANDBOX/pd/release-notes/connectors/c/3.4/3.4.10.md" "$SANDBOX/pd/moved.md"
pd "$SANDBOX/pd" audit
want_rc 1
want_err 'acknowledges a page that no'
mv "$SANDBOX/pd/moved.md" "$SANDBOX/pd/release-notes/connectors/c/3.4/3.4.10.md"
end

begin 'a page in both no-standalone and pending-postdownload is rejected'
write_allow "$SANDBOX/pd" <<'ALLOW'
no-standalone:
  - path: release-notes/connectors/c/3.4/3.4.10.md
    reason: "shipped only inside Server — DOCS-6962 fixture"

pending-postdownload:
  - path: release-notes/connectors/c/3.4/3.4.10.md
    reason: "DOCS-6962 fixture"
ALLOW
pd "$SANDBOX/pd" audit
want_rc 1
want_err 'listed twice'
end

begin 'a stale pending entry fails through doc-lint.sh too'
write_allow "$SANDBOX/pd" <<'ALLOW'
pending-postdownload:
  - path: release-notes/connectors/c/3.4/3.4.10.md
    reason: "DOCS-6962 fixture"
ALLOW
: > "$SANDBOX/pd/platform/post-download/mariadb-connector-c-3.4.10.md"
lint pd - "$NOFRAG" -- clean.md
want_rc 1
want_err 'stale entry'
rm -f "$SANDBOX/pd/platform/post-download/mariadb-connector-c-3.4.10.md"
end

begin 'an uncommitted pending entry is not overdue'
# The register still holds the entry from the case above, in the working tree only: a PR being
# written, which no age applies to.
pd "$SANDBOX/pd" pending
want_rc 0
want_err 'not committed yet'
want_out '1 pending-postdownload entry, 0 older than 5 days'
end

begin 'a pending entry that landed more than PENDING_DAYS ago is overdue'
# Committed with an old COMMITTER date, which is the one that counts: main is rebase-merged, so
# that is the day the entry landed. Undone at the end so later cases see the fixture commit.
( cd "$SANDBOX/pd" && git add .claude/hooks/doc-lint-allow.yml \
    && GIT_AUTHOR_DATE='2026-01-01T00:00:00Z' GIT_COMMITTER_DATE='2026-01-01T00:00:00Z' \
       git commit -q -m 'pending fixture' ) >/dev/null
pd "$SANDBOX/pd" pending
want_rc 1
want_err 'OVERDUE — release-notes/connectors/c/3.4/3.4.10.md'
want_err 'on main since 2026-01-01'
want_err 'DOCS-6962 fixture'
want_out '1 older than 5 days'
pd "$SANDBOX/pd" pending --older-than 100000
want_rc 0
want_out '0 older than 100000 days'
( cd "$SANDBOX/pd" && git reset -q --hard HEAD~1 ) >/dev/null
end

begin 'an old author date does not make a newly landed pending entry overdue'
write_allow "$SANDBOX/pd" <<'ALLOW'
pending-postdownload:
  - path: release-notes/connectors/c/3.4/3.4.10.md
    reason: "DOCS-6962 fixture"
ALLOW
( cd "$SANDBOX/pd" && git add .claude/hooks/doc-lint-allow.yml \
    && GIT_AUTHOR_DATE='2026-01-01T00:00:00Z' git commit -q -m 'pending fixture' ) >/dev/null
pd "$SANDBOX/pd" pending
want_rc 0
want_out '0 older than 5 days'
( cd "$SANDBOX/pd" && git reset -q --hard HEAD~1 ) >/dev/null
end

begin 'pending rejects a --older-than that is not a number of days'
pd "$SANDBOX/pd" pending --older-than soon
want_rc 2
want_err 'whole number of days'
rm -f "$SANDBOX/pd/.claude/hooks/doc-lint-allow.yml"
end

# ---- SKIP branches: a missing tool is a notice, never a failure ------------------------------

begin 'codespell absent is a SKIP notice on stderr, exits 0'
lint . - "$NOFRAG" -- server/typo.md
want_rc 0
want_err 'codespell not installed'
want_err 'SKIPPED'
end

begin 'lychee absent is a SKIP notice on stderr, exits 0'
lint . - "$NOFRAG" -- server/badlink.md
want_rc 0
want_err 'lychee not installed'
want_err 'SKIPPED'
end

begin 'a missing fragcheck.py is a SKIP notice, exits 0'
# Reached only because the sandbox has no .claude/hooks/fragcheck.py; DOC_LINT_SKIP_FRAGMENTS is
# deliberately NOT set here, so this exercises the absent-script branch rather than the opt-out.
lint . - -- server/clean.md
want_rc 0
want_err 'fragcheck.py not found'
want_err 'SKIPPED'
end

begin 'DOC_LINT_SKIP_FRAGMENTS=1 suppresses the anchor check silently'
lint . - "$NOFRAG" -- server/clean.md
want_rc 0
want_no_err 'fragcheck.py not found'
end

begin 'diagnostics go to stderr; stdout stays empty even on failure'
lint . - "$NOFRAG" -- server/dead-include.md
want_rc 1
want_empty_stdout
end

# ---- the tool-present branches: proof doc-lint actually REACHES its checkers -----------------
# This is the assertion DOCS-6409 would have failed: the script died at line 209, before either
# checker ran, and every SKIP-branch test above would still have passed.

if [ -n "$CODESPELL_DIR" ]; then
  begin 'codespell present: a misspelling fails with "possible misspellings" [needs codespell]'
  lint . "$CODESPELL_DIR" "$NOFRAG" -- server/typo.md
  want_rc 1
  want_err 'possible misspellings'
  want_no_err 'codespell not installed'
  end

  begin 'codespell present: -I .codespellignore is honoured [needs codespell]'
  lint . "$CODESPELL_DIR" "$NOFRAG" -- server/ignored-word.md
  want_rc 0
  end

  begin 'codespell present: SUMMARY.md is excluded, mirroring codespell.yml [needs codespell]'
  # SUMMARY.md carries the same misspelling as typo.md. GitBook truncates its link labels at 100
  # chars, often mid-word, so codespell.yml's files_ignore drops it — and doc-lint must match.
  lint . "$CODESPELL_DIR" "$NOFRAG" -- server/SUMMARY.md
  want_rc 0
  want_no_err 'possible misspellings'
  end
else
  skip 'codespell present: three cases' 'codespell not on PATH'
fi

if [ -n "$LYCHEE_DIR" ]; then
  begin 'lychee present: a dead relative link fails with "broken links" [needs lychee]'
  lint . "$LYCHEE_DIR" "$NOFRAG" -- server/badlink.md
  want_rc 1
  want_err 'broken links'
  want_no_err 'lychee not installed'
  end

  begin 'lychee present: a stale path never reaches lychee [needs lychee]'
  # The `[ -f "$f" ]` test in the argument filter is what makes this safe. Without it a path that
  # has been deleted or renamed since it was staged reaches lychee, which exits 1 with "Input
  # not found as file and not a valid URL" -- reported to the author as a broken LINK, on a page
  # that no longer exists. Only a tool-present case can catch that: with both checkers absent
  # the unfiltered path is inert, which is why the plain filter case above passes either way.
  lint . "$LYCHEE_DIR" "$NOFRAG" -- server/absent.md
  want_rc 0
  want_no_err 'broken links'
  end

  begin 'lychee present: a page with no links is not a failure [needs lychee]'
  # Pins the OUTCOME for a link-free page (a nav stub must never fail), not the carve-out branch
  # — a current lychee exits 0 here, so the branch is not reached. The stub case below covers it.
  lint . "$LYCHEE_DIR" "$NOFRAG" -- server/nolinks.md
  want_rc 0
  want_no_err 'broken links'
  end
else
  skip 'lychee present: two cases' 'lychee not on PATH'
fi

begin 'lychee "No links were found" is swallowed, not reported as broken links'
# Uses the stub lychee built above, because no current lychee binary can produce this. See the
# comment on the stub in build_sandbox.
lint . "$SANDBOX/stub" "$NOFRAG" -- server/nolinks.md
want_rc 0
want_no_err 'broken links'
want_no_err 'lychee not installed'
end

# --- report ----------------------------------------------------------------------------------
# A case group that opted out because its tool was missing is reported, not counted as a pass.
# CI sets DOC_LINT_TEST_REQUIRE_ALL=1 on the runner where it installs codespell and lychee, so a
# botched install turns into a red run instead of a green one that quietly tested less. Without
# it, "31 passed, 0 failed, 1 skipped" is indistinguishable from full coverage at a glance --
# the same trap as an empty-list guard that proves nothing about the path that fires (DOCS-6401).
if [ "${DOC_LINT_TEST_REQUIRE_ALL:-}" = "1" ] && [ "$SKIPS" -gt 0 ]; then
  printf 'FAIL: DOC_LINT_TEST_REQUIRE_ALL=1, but %d case group(s) opted out for a missing tool.\n' \
    "$SKIPS" >&2
  printf '      Every optional tool is expected on PATH here. Check the install steps.\n' >&2
  FAILURES=$((FAILURES + 1))
fi

echo
printf '%d passed, %d failed, %d skipped\n' "$PASSES" "$FAILURES" "$SKIPS"
# No trailing `exit 0`: falling off the end yields the status of the test below, which is 0 when
# nothing failed. Written this way because shellcheck 0.11 reports SC2329 ("this function is
# never invoked") for the EXIT-trap cleanup above when a script ends in an unconditional `exit`.
[ "$FAILURES" -eq 0 ] || exit 1
