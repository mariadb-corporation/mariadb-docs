---
name: all-sources
description: Search every source for the answer to a documentation question before anyone is asked. Trigger phrase "all sources" (also "check all sources", "search all sources", "/all-sources"). Given a question, a claim, or a DOCS ticket, it searches the related Jira tickets (DOCS, MDEV, MCDEV, GridGain GG), Slack channels and threads, source repos and GitHub (pull requests, commit history), Atlassian Confluence, Google Docs and Drive, and our own docs, then reports what each source says with quotes and dates. Read-only. If nothing answers it, it drafts one closed yes/no question for the right person but never sends it.
allowed-tools: Bash, Read, Grep, Glob, WebFetch, mcp__claude_ai_Slack__slack_search_public_and_private, mcp__claude_ai_Slack__slack_search_public, mcp__claude_ai_Slack__slack_search_channels, mcp__claude_ai_Slack__slack_search_users, mcp__claude_ai_Slack__slack_read_channel, mcp__claude_ai_Slack__slack_read_thread, mcp__claude_ai_Slack__slack_read_file, mcp__claude_ai_Atlassian_Rovo__getJiraIssue, mcp__claude_ai_Atlassian_Rovo__searchJiraIssuesUsingJql, mcp__claude_ai_Atlassian_Rovo__searchConfluenceUsingCql, mcp__claude_ai_Atlassian_Rovo__search, mcp__claude_ai_Atlassian_Rovo__getConfluencePage, mcp__claude_ai_Atlassian_MCP__getJiraIssue, mcp__claude_ai_Atlassian_MCP__searchJiraIssuesUsingJql, mcp__claude_ai_Atlassian_MCP__searchConfluence, mcp__claude_ai_Atlassian_MCP__getConfluenceContent, mcp__claude_ai_Google_Drive__search_files, mcp__claude_ai_Google_Drive__read_file_content, mcp__claude_ai_Google_Docs__read_doc
owners: [tauseef.khan]
last_verified: 2026-12-14
status: active
---

# all-sources

Say **"all sources"** (with a question, a claim, or a ticket) and this skill looks in every place
the answer could already be, before anyone is asked. Most "needs engineering" questions turn out
to be answered in a Slack thread, a commit message, or a test. It reports what it found, with
quotes. It does **not** edit docs, post, comment, transition tickets, or commit.

## 0. Input

Take whatever was given: a question ("does Enterprise Manager check a license key?"), a claim from
a page ("the page says X"), or a `DOCS-XXXX` key. For a DOCS key, read the ticket first
(`getJiraIssue`, cloudId `164b0d33-ee39-4b4d-b1d5-e71a97376560`) and follow its links.

Then write down 3 to 6 **search terms** before searching: exact identifiers (variable names,
function names, error text), the feature name, the ticket keys, and spelling variants
(`wsrep_sst_method` and `wsrep sst method`, `mariabackup` and `mariadb-backup`).

## 1. The sources, in this order

Search all of them, even if an early one answers, so contradictions show up. Stop reading a source
once it has told you what it can.

1. **Jira.** The DOCS ticket and everything it links.
   - `mariadbcorp.atlassian.net` (DOCS, MCDEV, K8SDKR, MENT): the Atlassian **Rovo** tools. MCDEV keys
     were renumbered in Oct 2026: find a ticket by summary, not by an old key.
   - MariaDB Jira (MDEV, MENT, TODO): a separate Jira from the one above, on Atlassian Cloud since
     21 Dec 2026 (DOCS-7299). Scripts use `https://mariadb.atlassian.net` with an API token
     (`.claude/README.md` › *Setup*, step 3): `curl -u "$(git config user.email):$(cat ~/.config/mariadb-jira/api-token)" https://mariadb.atlassian.net/rest/api/2/issue/MDEV-N?fields=summary,status,resolution,fixVersions,description,comment`.
     Search with `/rest/api/2/search/jql?jql=...&fields=...` (Cloud has no `/rest/api/2/search`).
     Links to `jira.mariadb.org` still work for people: they redirect to the new site.
   - GridGain Jira (`GG-`, `CC-`, `QA-`): `ggsystems.atlassian.net` through the **Atlassian MCP**
     connector (`mcp__claude_ai_Atlassian_MCP__*`), not Rovo. Pass `ggsystems.atlassian.net` as cloudId.
   - Use `fixVersions` and `released` to say whether something has shipped. Jira dates are plans.
2. **Slack.** Search public and private (`slack_search_public_and_private`), exact identifiers first,
   then the ticket key, then natural language.
   - **Read the threads.** Answers are usually replies. A channel read shows only top-level messages.
     Use `slack_read_thread` with the parent `ts`.
   - Useful channels: #galera, #codership-mysql-mariadb, #docs-internal, #docs-talk, #enterprise-manager,
     #mdb-cloud-enterprise-manager, #ai-retrieval, #sky-backup, #proj-gridgain-license-support,
     #prj-license-key, #maxscale-engineering. DMs are readable with a user id as the channel id.
   - **Never open `int-*` customer channels**, even if a result points there. Say a hit exists and stop.
3. **Source code and history**, at the version the docs describe.
   - The workspace clones first (`server`, `MariaDBEnterprise`, `MaxScalePriv`, the connectors, `galera`,
     `codership-galera`, `skysql-*`, `mariadb-enterprise-operator`). Check release **tags**, not only the
     checkout: `git grep -n PATTERN "${tag}" -- path`. In zsh always write `"${ref}:path"` with braces.
   - **Refresh every clone before you search it (MANDATORY).** Run `git fetch --quiet --tags origin` in
     each repo the search will read, from inside that repo (the sandbox may need to be off). Fetch only
     updates remote-tracking refs and tags. Never `git pull`, `checkout`, `reset` or `merge`: the user's
     checkout and branch stay untouched. Then search the fetched refs (`origin/<branch>`, `"${tag}"`),
     **not the working tree**, because the checkout can be months behind or on an unreleased branch.
     Record per repo in the report: `fetched at <time>, <ref> @ <short SHA>, N commits behind the
     checkout`. If a fetch fails (no network, private repo, renamed repo), say so in "Not reachable or
     not checked", measure drift with `git log -1 <ref> -- <file>` and search what is there: a failed
     fetch is not a verification gap by itself. Skip repos the question does not touch; if the user says
     "all repos", fetch every clone in the workspace.
   - History answers intent: `git log -S"text" -- path`, the commit message in full, then the pull request.
   - GitHub through the stored login: `GH_CONFIG_DIR=$HOME/.config/gh-claude /opt/homebrew/bin/gh ...`
     (needs the sandbox off). `gh search prs --repo OWNER/REPO "MDEV-N"`, then the review comments with
     `gh api repos/OWNER/REPO/pulls/N/comments`. A 404 on a private repo means no access: report that, do not guess.
   - Check that a clone is current (`git log -1 <ref>`, or fetch the one branch and compare `FETCH_HEAD`).
     A branch can be months old, and a feature branch can disagree with the main branch.
   - Tests prove behavior better than comments. `mysql-test/` results and test names count as evidence.
4. **Confluence.** `searchConfluenceUsingCql` (Rovo) for mariadbcorp, `searchConfluence` (Atlassian MCP)
   for GridGain. Read the page; do not rely on the excerpt.
5. **Google Docs and Drive.** `search_files`, then `read_file_content` or `read_doc`.
6. **Our own docs, release notes and the live site.** `grep` the repo (skip `research/`), and
   `curl -s https://mariadb.com/docs/...` for what is actually published. Release notes are
   historical: do not treat an old note as current behavior.
7. **Vendor docs**, when the question compares products (for example the MySQL 8.4 manual). Quote verbatim
   and give the URL. Treat a summarized page as unverified.

## 2. How to weigh what you find

- **Source-proven** (code, tests, a commit) beats **engineer-stated** (Slack, ticket comment), which
  beats **doc-stated**. Say which kind each hit is.
- Quote at most 30 words, verbatim, with who, where and when. Never present a paraphrase as a quote.
- Say how old an answer is. A 13-month-old Slack answer about a product that is still changing needs a
  re-confirmation; a code fact at a named tag does not.
- A failed fetch or a 404 is not a finding. Say what you could not reach.
- Differences between versions are the usual trap: always say **which version, tag or branch** a fact is for.

## 3. Report

Give the user, in this order:

1. **Answer status:** ANSWERED, PARTLY ANSWERED, or NOT FOUND, in one line.
2. **Evidence table:** `Source | Where (link, ts, commit, path:line) | Date | What it says | Kind` for each useful hit.
3. **Contradictions** between sources, if any.
4. **Repos refreshed, and what was not reachable or not checked:** one line per repo (`repo: fetched,
   ref @ SHA, N behind` or `fetch failed`), then private repos with no access, branches missing from the
   clone, and so on. If the answer came entirely from Slack or Jira and no repo was searched, say
   "no source searched" instead of leaving the line out.
5. **If NOT FOUND or PARTLY:** one **closed, product-only yes/no question** for the right person and
   channel, with a one-line summary of what the code or sources already show. Rules for it: it asks how
   the product behaves, never what the docs should say; one question per message; short. It is **drafted,
   not sent.** Sending goes through the normal flow (show the final text, get a yes, confirm once more).

When a DOCS ticket was given, also append the evidence to `research/DOCS-XXXX.md` (gitignored paper trail;
see `dev-docs/cookbook-fact-trail.md`).

## 4. Hard rules

- **Read-only.** No Slack posts, no Jira comments or transitions, no commits, no edits to docs. A
  `git fetch` is allowed (it changes no working tree); a `git pull`, `checkout` or `reset` is not.
- Never print or log a token, password or key. This skill needs none for MDEV (anonymous).
- Private channels, DMs and customer data stay in the session. Do not paste them into tickets.
- Do not ask an engineer anything this skill can still find.

## 5. Hand-off

Once the answer is clear: `/doc-ticket DOCS-XXXX` to write the edit, `doc-impact` to scope it, or
`verify-claims` to re-audit a fact-check report later.
