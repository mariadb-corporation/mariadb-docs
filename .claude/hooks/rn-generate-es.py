#!/usr/bin/env python3
"""rn-generate-es.py — draft an Enterprise Server release's fix lists from Jira and git.

WHY THIS EXISTS
    Enterprise Server release notes and changelogs came from the "Release
    Notes script" Apps Script project: create_ES_RN_doc_v2() and
    create_ES_Changelog_doc_v2(), which write Google Docs that are edited and
    pasted into GitBook. DOCS-7287 (the 2026 Q4 releases 10.6.28-25,
    11.4.14-11, 11.8.10-7, and 12.3.4-2) reimplemented the script from its
    source, ran both side by side, and checked every item against the release
    commits. The script's scope fails in the same ways as the Community
    Server one (see rn-generate.py, DOCS-7099):

      * RN_VERSION_CONFIG.supportedES had no 12.3, so 12.3.4-2 got nothing
        of its own.
      * It trusts the Jira fix version. In Q4, 9 to 31 selected tickets per
        release had no commit in the release, and 40 to 120 tickets named in
        the release's new commits were missing from the selection.
      * Its cherry-pick filter (detectCherryPickedIssues) dropped Community
        Server fixes that had been cherry-picked into Enterprise, which are
        exactly the fixes Enterprise users get. Dropped on 2026-12-14.

    This script applies the script's field rules to one release, corrects the
    list against the release commits, and then applies Ralf Gebhardt's review
    rules from the Q4 round. It only reads: jira.mariadb.org over REST, and
    `git log` in the MariaDBEnterprise clone. It never fetches, checks out,
    or resets, so fetch the clone first.

SELECTION (the script's field rules, from RN_buildMaintenanceJQL, docType ES)
    Projects MDEV and MENT, status Done or Closed, resolution Done or Fixed,
    fix version this release ("11.8.10-7") or its Community Server base
    ("11.8.10") when MDEV has that version, and one of:
      * a non-Task whose Affects Version is not "N/A"
      * an MDEV Task or New Feature
      * a MENT Task labeled cherry-pick or with "cherry" in its summary
      * a MENT New Feature
    and Bug Category (customfield_13205) not "Not for ES Release Notes" or
    "Not for Release Notes". Not reproduced: the backport-label clause
    (cf[11404] = RM_BACKPORT_<year>_Q<n>), which selected nothing extra in Q4.

CORRECTION AGAINST THE RELEASE COMMITS (decided 2026-12-14, DOCS-7287)
    Keys are read from whole commit messages (subject and body), MDEV and MENT
    alike: Enterprise commits often name the MENT only in the body.
      1. Drop a selected ticket that no commit reachable from --rev names.
         Exception: keep a MENT whose linked MDEV is named in the release's
         new commits (the MENT tracks a Community Server fix).
      2. Drop a selected ticket already named in --prev's history: it shipped
         in an earlier release.
      3. Add a ticket named in the new commits (--prev..--rev) that the
         selection missed, when it is resolved Fixed or Done and its Bug
         Category is not a "Not for ... Release Notes" one. Flagged.
      4. Flag the rest of the editorial questions (REVIEW FLAGS below).
    A MENT that is not a New Feature and whose linked MDEV is also listed is
    a duplicate: the MDEV stays and the MENT is dropped.

    MENT New Features with this fix version are listed separately, for the
    hand-written Backports section and its backports-<version>.md include.
    Confirm each one in the source before writing it up: in Q4 two of the
    candidates (MDEV-32188, MDEV-40996) were not features of the release.

WHERE EACH ITEM GOES
    Release notes page (Notable Changes, then Issues Fixed by Bug Category):
      * "## Notable Changes" is for interface changes users must know about:
        new options, platform support, the Galera version. Ralf's rule
        (2026-12-15): plain bug fixes go under Issues Fixed even when Jira's
        Bug Category says "Notable changes" (MDEV-38918, MDEV-41800 in Q4),
        and packaging improvements are not notable either (MDEV-40608). So no
        item goes to Notable Changes from Jira alone. A ticket whose category
        is "Notable changes" goes under "Can result in unexpected behaviour",
        flagged; promote it with the decisions file's "notable" list. The
        Debian or platform lines and the Galera line are written by hand.
      * Issues Fixed sections, in page order: Can result in data loss, Can
        result in hang or crash, Can result in unexpected behaviour, Related
        to install and upgrade, Related to performance, Unexpected results.
        Bug Category "Backports", or none, lands in "Can result in unexpected
        behaviour", flagged.
    Changelog only (left off the release notes page, listed in the
    changelog):
      * Debug-build-only fixes (Ralf, 2026-12-15): a Release Note Summary
        that says the fix is for debug builds only ("Debug-build-only fix:",
        MDEV-40543) or that it fixes a sanitizer error ("Fix MSAN error ...",
        MDEV-40616) in its first line, or no Release Note Summary and a Jira summary naming an assertion failure or a
        sanitizer report (ASAN, MSAN, UBSAN, TSAN, valgrind,
        heap-use-after-free and the like). A Release Note Summary that
        describes a real failure stays on the page even when it mentions the
        sanitizer that found it (MDEV-22848, an out-of-bounds write detected
        by AddressSanitizer, stayed in Q4), and so does one that adds "debug
        builds crashed instead" (MDEV-39792).
      * The script's ES filters: summary patterns for test or compile fixes,
        components Compiling, Packaging, and Tests, and priority below
        Major. The "include" decision overrides them.
    Neither page:
      * Storage engines Enterprise Server doesn't ship (Ralf, 2026-12-15):
        components "Storage Engine - " Cassandra, Connect, DuckDB, Mroonga,
        and Videx. They reached the Q4 changelogs through the ES-filter list
        and were removed at review.
      * The decisions file's "drop" entries.

TEXT
    The Release Note Summary (customfield_13206), else the Jira summary, with
    rn-generate.py's rules (one line, lists flattened with semicolons, no
    trailing period, Markdown escaped outside code spans). On top of that:
    an "AI generated:" prefix and "patch by ..." credits are removed, a
    multi-sentence note is joined with semicolons (no periods in release-note
    lists), and identifiers with an underscore go in code spans. A
    replacement text in the decisions file wins.

REVIEW FLAGS (written to the review file; the script never removes these)
    Added from the commits (rule 3), kept by the MENT exception, AI-generated
    summaries, no Release Note Summary, Jira category "Notable changes" or
    "Backports" or none, moved to the changelog as a debug fix, and
    regression wording. Ralf's rule for regressions (2026-12-15): name the
    Enterprise Server version that introduced it, not the Community Server
    one. Find the regressing MDEV (its "Problem/Incident" link), check which
    ES release branch first contains it, and if the cause is new in this
    same release, drop the bullet.

    Expect editorial removals at review on top of all this. In Q4 Ralf also
    cut fixes that fit no rule (MDEV-32401, MDEV-37198, MDEV-39245,
    MDEV-40174, MDEV-40281, MDEV-40854, MDEV-41154, MDEV-41385, MDEV-41407,
    MDEV-41691, MDEV-41800, MDEV-41870), and an entry he cut came off every
    Q4 page that listed it.

DECISIONS FILE (--decisions, JSON; every key optional)
    "notable":  [keys]                 promote to Notable Changes
    "include":  {key: category|null}   list despite the ES filters
    "category": {key: category}        override the Bug Category
    "drop":     {"*"|version: {key: reason}}     off both pages
    "changelog_only": {"*"|version: {key: reason}}   off the release notes page
    "merge_into": {key: reason}        drop, as covered by another entry
    "text":     {key: {"*"|version: text}}
    "features_confirmed" / "features_rejected": {key: note}
    rn-generate-es-decisions-2026q4.json, beside this script, is the 2026 Q4
    round's file as published; copy it for the next round and replace its
    entries.

OUTPUT (--out DIR)
    <version>.rn.md         "## Notable Changes" and "## Issues Fixed",
                            ready to paste between the hand-written sections
    <version>.changelog.md  the changelog's "## Issues Fixed" list: every
                            release notes item, then the changelog-only ones
    <version>.review.md     flags, backported features, and every ticket left
                            out, with the reason
    The hand-written parts stay hand-written: Fixed Security
    Vulnerabilities, Backports, Changes in Storage Engines, Platforms, and the
    page frame. Copy them from the previous release's page.

PROVEN
    On DOCS-7287 (2026-12-15), run against the four Q4 releases with
    rn-generate-es-decisions-2026q4.json, it reproduced the published pages:
    every changelog key for key, and every release notes page key for key
    and section for section. The one exception is MDEV-40543 on 12.3.4-2, a
    "Debug-build-only fix" the review missed, which the generator leaves
    off. Without the decisions file, it differed only by those decisions:
    Ralf's editorial cuts, the internal tickets dropped as not user-facing,
    and the Notable Changes promotions. 95% of the bullets came out word for
    word as published (609 of 637); the rest had been reworded by hand.

USAGE
    rn-generate-es.py --version 11.8.10-7 --rev <release commit>
                      --prev origin/11.8.9-6 [--repo <MariaDBEnterprise clone>]
                      [--decisions FILE.json] --out DIR

    --rev is the release commit from the release TODO's table, or
    origin/<version> once that branch exists (dbart creates one per release).
    --prev is the previous release's branch. The token is found as for
    rn-generate.py and is never printed.

Exit: 0 = files written, 2 = usage error, missing token, or a ref git cannot
resolve.
"""

import argparse
import importlib.util
import json
import os
import pathlib
import re
import subprocess
import sys
import urllib.parse
import urllib.request

HERE = pathlib.Path(__file__).resolve().parent
_spec = importlib.util.spec_from_file_location('rn_generate', HERE / 'rn-generate.py')
rn = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(rn)

JIRA = 'https://jira.mariadb.org'
FIELDS = ('summary,status,resolution,priority,fixVersions,issuetype,components,versions,'
          'customfield_13205,customfield_13206,issuelinks,labels')
KEY_RE = re.compile(r'\b(?:MDEV|MENT)-\d+\b', re.I)
CATS = ['Can result in data loss', 'Can result in hang or crash', 'Can result in unexpected behaviour',
        'Related to install and upgrade', 'Related to performance', 'Unexpected results']
FALLBACK = 'Can result in unexpected behaviour'
NOT_FOR = ('not for release notes', 'not for es release notes')
UNSHIPPED_ENGINES = {'Storage Engine - ' + e for e in ('Cassandra', 'Connect', 'DuckDB', 'Mroonga', 'Videx')}
ES_FILTER_COMPONENTS = {'Compiling', 'compiling', 'packaging', 'Packaging', 'Tests', 'Tests, MTR'}
ES_FILTER_SUMMARY = [re.compile(p, re.I) for p in (r'fix\s+test', r'test\s+fix', r'compilation\s+fix',
                                                   r'compile\s+fix', r'compilation\s+error', r'compiler\s+warning')]
PRIORITIES = ['Blocker', 'Critical', 'Major', 'Minor', 'Trivial']
DEBUG_RE = re.compile(r'assert|\b[AMUT]SAN\b|AddressSanitizer|MemorySanitizer|UndefinedBehaviorSanitizer|'
                      r'valgrind|sanitizer|heap-use-after-free|heap-buffer-overflow|stack-buffer|'
                      r'use-after-poison|runtime error', re.I)
DEBUG_ONLY_RE = re.compile(r'debug[- ]builds?[- ]only|debug[- ]only|debug assertion only|only (in|on|with) debug|'
                           r'^\s*fix(es|ed)?\s+(an?\s+|the\s+)?(\w+\s+)?([AMUT]SAN|valgrind|sanitizer)', re.I)
REGRESSION_RE = re.compile(r'regression|introduced (in|by)', re.I)
KEEP_CAPS = {'MariaDB', 'InnoDB', 'Galera', 'MaxScale', 'ColumnStore', 'Aria', 'MyISAM', 'MyRocks', 'OpenSSL',
             'WolfSSL', 'Windows', 'Linux', 'Debian', 'Ubuntu', 'SLES', 'RHEL', 'Spider', 'Mroonga', 'Connect',
             'Enterprise', 'Community', 'Server', 'Unix', 'SELinux', 'AppArmor', 'Kerberos', 'GSSAPI', 'PAM',
             'Raft', 'Oracle', 'MySQL', 'S3'}
ABBREV = re.compile(r'(?:\be\.g|\bi\.e|\betc|\bvs|\bapprox|\bNo)$', re.I)


def die(msg):
    print(f'rn-generate-es: {msg}', file=sys.stderr)
    sys.exit(2)


def search(tok, jql):
    out, start = [], 0
    while True:
        q = urllib.parse.urlencode({'jql': jql, 'fields': FIELDS, 'startAt': start,
                                    'maxResults': 200, 'validateQuery': 'false'})
        req = urllib.request.Request(f'{JIRA}/rest/api/2/search?{q}', headers={'Authorization': 'Bearer ' + tok})
        d = json.load(urllib.request.urlopen(req))
        out += d['issues']
        start += len(d['issues'])
        if start >= d['total'] or not d['issues']:
            return out


def fetch(tok, keys):
    out, keys = {}, sorted(keys)
    for i in range(0, len(keys), 100):
        for x in search(tok, 'key in (%s)' % ','.join(keys[i:i + 100])):
            out[x['key']] = x
    return out


def mdev_versions(tok):
    req = urllib.request.Request(f'{JIRA}/rest/api/2/project/MDEV/versions',
                                 headers={'Authorization': 'Bearer ' + tok})
    return {v['name'] for v in json.load(urllib.request.urlopen(req))}


def git_keys(repo, *args):
    r = subprocess.run(['git', '-C', repo, 'log', '--format=%B', *args], capture_output=True, text=True)
    if r.returncode:
        die(f'git log {" ".join(args)}: {r.stderr.strip()}')
    return {k.upper() for k in KEY_RE.findall(r.stdout)}


def selection_jql(fix_versions):
    fv = ', '.join(f'"{v}"' for v in fix_versions)
    return ('project in (MDEV, MENT) AND status in (Done, Closed) AND resolution in (Done, Fixed) '
            f'AND fixVersion in ({fv}) '
            'AND (type != Task AND (affectedVersion != "N/A" OR affectedVersion is EMPTY) '
            'OR type in (Task, "New Feature") AND project = MDEV '
            'OR type = Task AND project = MENT AND (labels in (cherry-pick) OR summary ~ cherry) '
            'OR project = MENT AND type = "New Feature") '
            'AND resolution != Duplicate '
            'AND ("Bug Category" is EMPTY OR "Bug Category" not in ("Not for ES Release Notes", "Not for Release Notes"))')


def category(f):
    c = f.get('customfield_13205')
    return (c if isinstance(c, str) else (c or {}).get('value')) or ''


def components(f):
    return {c['name'] for c in f.get('components') or []}


def linked_mdevs(f):
    out = set()
    for link in f.get('issuelinks') or []:
        k = (link.get('inwardIssue') or link.get('outwardIssue') or {}).get('key', '')
        if k.startswith('MDEV-'):
            out.add(k)
    return out | set(re.findall(r'MDEV-\d+', f.get('summary') or ''))


def es_filter(f):
    """The Apps Script's RN_filterIssuesForES rules, minus the cherry-pick filter."""
    s = f.get('summary') or ''
    if any(p.search(s) for p in ES_FILTER_SUMMARY):
        return 'summary looks like a test or compile fix'
    hit = sorted(components(f) & ES_FILTER_COMPONENTS)
    if hit:
        return 'component ' + hit[0]
    p = (f.get('priority') or {}).get('name', 'Minor')
    if p in PRIORITIES and PRIORITIES.index(p) > PRIORITIES.index('Major'):
        return 'priority ' + p
    return None


def _lower_first(word):
    if word == 'A':
        return 'a'
    if word in KEEP_CAPS or not re.fullmatch(r"[A-Z][a-z']+", word):
        return word
    return word[0].lower() + word[1:]


def no_periods(t):
    """Release-note bullets take no full stops: sentences are joined with semicolons."""
    out, i = [], 0
    for m in re.finditer(r"\.\s+(?=([A-Z][\w']*))", t):
        before = t[i:m.start()]
        if ABBREV.search(before) or re.search(r'\b[A-Z]$', before) or before.endswith('..'):
            continue
        out.append(t[i:m.start()] + '; ')
        i = m.end()
        t = t[:i] + _lower_first(m.group(1)) + t[i + len(m.group(1)):]
    out.append(t[i:])
    t = ''.join(out).rstrip()
    while t.endswith('.') and not t.endswith('..'):
        t = t[:-1].rstrip()
    return t


def code_token(m):
    """Wrap an identifier containing an underscore in a code span, punctuation outside."""
    tok = m.group(0)
    lead = re.match(r"[(\"'“]*", tok).group(0)
    core, trail = tok[len(lead):], ''
    while core and (core[-1] in ',;:."\'”' or (core[-1] == ')' and core.count(')') > core.count('('))):
        trail, core = core[-1] + trail, core[:-1]
    if core.count("'") % 2 and trail.startswith("'"):
        core, trail = core + "'", trail[1:]
    if lead.endswith("'") and trail.startswith("'"):
        lead, trail = lead[:-1], trail[1:]
    return f'{lead}`{core}`{trail}' if core else tok


def escape(text):
    """rn-generate.py's escaping without its `x' fix, which text_of() has already
    applied: run again after the code spans are added, it would pair a closing
    backtick with a later apostrophe ("row's" in MDEV-41665)."""
    out = []
    for part in re.split(r'(`[^`]*`)', text):
        if len(part) > 1 and part.startswith('`') and part.endswith('`'):
            out.append(part)
        else:
            part = re.sub(r'(?<!\\)([_*])', r'\\\1', part)
            out.append(part.replace('<', '\\<').replace('`', '\\`'))
    return ''.join(out)


def text_of(f, override=None):
    raw = override or (f.get('customfield_13206') or '').strip() or f.get('summary') or ''
    raw = re.sub(r'^\s*AI generated:\s*', '', raw, flags=re.I)
    raw = re.sub(r'\(\s*patch\s+(by|contributed\s+by)\s+[^)]*\)', '', raw, flags=re.I)
    raw = re.sub(r'[ \t]*\bpatch\s+(by|contributed\s+by)\s+[^.\n]*\.?', '', raw, flags=re.I)
    t = no_periods(rn.flatten(raw))
    t = re.sub(r"`([^`']+)'", r'`\1`', t)
    parts = re.split(r'(`[^`]*`)', t)
    t = ''.join(p if p.startswith('`') else re.sub(r'\S*(?<!\\)_\S*', code_token, p) for p in parts)
    t = escape(t)
    first = re.match(r"[a-z][a-z']*(?=\s)", t)
    if first and not first.group(0).startswith(('mariadb', 'mysql')):
        t = t[0].upper() + t[1:]
    return t


def bullet(key, text):
    return f'* {text} ([{key}](https://jira.mariadb.org/browse/{key}))'


def key_sort(k):
    p, n = k.split('-')
    return (p, int(n))


def main(argv):
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--version', required=True, help='Enterprise Server release, e.g. 11.8.10-7')
    ap.add_argument('--rev', help='release commit (default origin/<version>)')
    ap.add_argument('--prev', required=True, help="previous release's ref, e.g. origin/11.8.9-6")
    ap.add_argument('--repo', default=os.path.expanduser('~/src/mariadb-corporation/MariaDBEnterprise'))
    ap.add_argument('--decisions', help='editorial decisions JSON (see the docstring)')
    ap.add_argument('--out', required=True, help='directory for the three output files')
    a = ap.parse_args(argv)

    m = re.fullmatch(r'(\d+\.\d+)\.(\d+)-(\d+)', a.version)
    if not m:
        die(f'--version {a.version}: expected X.Y.Z-N')
    series, base = m[1], a.version.rsplit('-', 1)[0]
    rev = a.rev or f'origin/{a.version}'
    dec = json.load(open(a.decisions)) if a.decisions else {}
    tok = rn.token()

    cur, old = git_keys(a.repo, rev), git_keys(a.repo, a.prev)
    new = cur - old
    fvs = [a.version] + ([base] if base in mdev_versions(tok) else [])
    selected = {i['key']: i for i in search(tok, selection_jql(fvs))}

    review = {'flags': {}, 'out': {}, 'features': {}}
    flag = lambda k, why: review['flags'].setdefault(k, []).append(why)
    leave = lambda k, why: review['out'].setdefault(k, why)

    # Rules 1 and 2, with the MENT exception
    final = set()
    for k, x in selected.items():
        if k not in cur:
            hit = sorted(linked_mdevs(x['fields']) & new) if k.startswith('MENT-') else []
            if hit:
                final.add(k)
                flag(k, f'kept: no commit names it, but linked {", ".join(hit)} is in the new commits')
            else:
                leave(k, 'rule 1: no release commit names it')
        elif k in old:
            leave(k, f'rule 2: already in {a.prev}')
        else:
            final.add(k)
    # Rule 3
    extra = fetch(tok, new - set(selected))
    for k, x in extra.items():
        f = x['fields']
        if (f.get('resolution') or {}).get('name') in ('Fixed', 'Done') and category(f).lower() not in NOT_FOR:
            final.add(k)
            tags = [v['name'] for v in f.get('fixVersions') or [] if v['name'].startswith(series + '.')]
            flag(k, 'rule 3: added from the release commits'
                 + (f' (Jira fix version {", ".join(tags)})' if tags else ' (no fix version in this series)'))
    issues = {**selected, **extra}

    for scope in ('*', a.version):
        for k, why in dec.get('drop', {}).get(scope, {}).items():
            if k in final:
                final.discard(k)
                leave(k, 'decision: ' + why)
    for k, why in dec.get('merge_into', {}).items():
        if k in final:
            final.discard(k)
            leave(k, 'decision, merged: ' + why)
    for k in list(final):
        f = issues[k]['fields']
        if k.startswith('MENT-') and f['issuetype']['name'] != 'New Feature':
            dup = sorted(linked_mdevs(f) & final)
            if dup:
                final.discard(k)
                leave(k, f'duplicate of {", ".join(dup)}, which is listed')

    rows = {c: [] for c in ['Notable Changes'] + CATS}
    changelog_only = []
    for k in sorted(final, key=key_sort):
        f = issues[k]['fields']
        t = dec.get('text', {}).get(k, {})
        override = t.get(a.version) or t.get('*')
        text = text_of(f, override)
        if k in dec.get('notable', []):
            rows['Notable Changes'].append((k, text))
            continue
        if f['issuetype']['name'] == 'New Feature' or k in dec.get('features_confirmed', {}) \
                or k in dec.get('features_rejected', {}):
            note = dec.get('features_confirmed', {}).get(k) or dec.get('features_rejected', {}).get(k) \
                or 'confirm in the source before writing it up'
            review['features'][k] = (text, note)
            continue
        engines = sorted(components(f) & UNSHIPPED_ENGINES)
        if engines:
            leave(k, f'{engines[0]}: Enterprise Server does not ship this engine')
            continue
        if not override and re.match(r'\s*AI generated:', f.get('customfield_13206') or '', re.I):
            flag(k, 'Release Note Summary was AI generated: check the wording')
        if not (f.get('customfield_13206') or '').strip() and not override:
            flag(k, 'no Release Note Summary: the text is the Jira summary')
        if REGRESSION_RE.search(text):
            flag(k, 'regression: name the Enterprise Server version that introduced it, '
                    'or drop the bullet if the cause is new in this release')
        included = k in dec.get('include', {})
        why = None if included else es_filter(f)
        for scope in ('*', a.version):
            if not why and k in dec.get('changelog_only', {}).get(scope, {}):
                why = 'decision: ' + dec['changelog_only'][scope][k]
        rns = (f.get('customfield_13206') or '').strip()
        if not why and not override and (DEBUG_ONLY_RE.search(rns.split('\n', 1)[0]) or (not rns and DEBUG_RE.search(f.get('summary') or ''))):
            why = 'debug-build-only fix (assertion or sanitizer)'
        if why:
            changelog_only.append((k, text))
            leave(k, f'changelog only: {why}')
            continue
        cat = dec.get('category', {}).get(k) or dec.get('include', {}).get(k) or category(f)
        if cat == 'Notable changes':
            flag(k, 'Jira says "Notable changes": listed under Issues Fixed unless it is an interface change')
        elif cat == 'Backports':
            flag(k, 'Bug Category "Backports": give it a severity category')
        elif cat not in CATS:
            flag(k, f'Bug Category "{cat or "none"}": placed under {FALLBACK}')
        rows[cat if cat in CATS else FALLBACK].append((k, text))

    out = pathlib.Path(a.out)
    out.mkdir(parents=True, exist_ok=True)
    page = ['## Notable Changes', ''] + [bullet(k, t) for k, t in rows['Notable Changes']] + ['', '## Issues Fixed', '']
    for c in CATS:
        if rows[c]:
            page += [f'### {c}', ''] + [bullet(k, t) for k, t in rows[c]] + ['']
    (out / f'{a.version}.rn.md').write_text('\n'.join(page).rstrip() + '\n')
    allfix = rows['Notable Changes'] + [x for c in CATS for x in rows[c]] + changelog_only
    (out / f'{a.version}.changelog.md').write_text('\n'.join(['## Issues Fixed', ''] + [bullet(k, t) for k, t in allfix]) + '\n')

    rv = [f'# Review: MariaDB Enterprise Server {a.version}', '',
          f'Release commit {rev}, previous release {a.prev}. Jira fix versions: {", ".join(fvs)}.', '',
          f'## Flagged items on the release notes page or changelog ({len(review["flags"])})', '']
    rv += [f'- {k}: {"; ".join(w)}' for k, w in sorted(review['flags'].items(), key=lambda x: key_sort(x[0]))]
    rv += ['', f'## Backported features, for the Backports section ({len(review["features"])})', '']
    rv += [f'- {k}: {t} [{n}]' for k, (t, n) in sorted(review['features'].items(), key=lambda x: key_sort(x[0]))]
    rv += ['', f'## Not on the release notes page ({len(review["out"])})', '']
    rv += [f'- {k}: {w}' for k, w in sorted(review['out'].items(), key=lambda x: key_sort(x[0]))]
    (out / f'{a.version}.review.md').write_text('\n'.join(rv) + '\n')

    listed = sum(len(v) for v in rows.values())
    print(f'{a.version}: {len(selected)} selected in Jira, {len(new)} keys in the new commits; '
          f'{listed} on the release notes page, {len(allfix)} in the changelog, '
          f'{len(review["flags"])} flagged, {len(review["features"])} features to confirm', file=sys.stderr)
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
