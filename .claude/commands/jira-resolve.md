---
description: Hand a DOCS ticket off for editorial review — comment with the PR link and transition to Review. (Use /jira-close after merge.)
argument-hint: DOCS-XXXX (optional — inferred from the current branch if omitted)
allowed-tools: Bash, Read, Grep, Glob, mcp__claude_ai_Atlassian_MCP__getJiraIssue, mcp__claude_ai_Atlassian_MCP__executeRead, mcp__claude_ai_Atlassian_MCP__transitionJiraIssue, mcp__claude_ai_Atlassian_MCP__addOrEditJiraIssueComment, mcp__claude_ai_Atlassian_MCP__getAccessibleAtlassianResources, mcp__atlassian-mariadb__getJiraIssue, mcp__claude_ai_Atlassian_Rovo__getJiraIssue, mcp__atlassian-mariadb__getTransitionsForJiraIssue, mcp__claude_ai_Atlassian_Rovo__getTransitionsForJiraIssue, mcp__atlassian-mariadb__transitionJiraIssue, mcp__claude_ai_Atlassian_Rovo__transitionJiraIssue, mcp__atlassian-mariadb__addCommentToJiraIssue, mcp__claude_ai_Atlassian_Rovo__addCommentToJiraIssue, mcp__atlassian-mariadb__getAccessibleAtlassianResources, mcp__claude_ai_Atlassian_Rovo__getAccessibleAtlassianResources
---

# /jira-resolve

Run the **RESOLVE** procedure in `.claude/skills/jira/SKILL.md` for `$ARGUMENTS`.

- Run the skill's **Setup** connection check first.
- Resolve the key from the argument, or infer it from the current branch's `DOCS-XXXX` prefix.
- Stop if the ticket is already in Review/Closed (idempotent).
- Find the PR link (`gh pr view` or the `DOCS-XXXX` commit on `origin/main`); ask if none found.
  If the work is only direct commits on `origin/main` (no PR), say so and ask before handing off;
  the comment then lists the commits under `**Docs commits (pushed to main, no PR):**`.
- Post **one combined Markdown comment**: the `**Docs PR:**` link pinned at the top, then the
  **fact-check report** (found by key under `reports_dir`, grouped by space:
  `<space>/DOCS-XXXX/report.md`) below a `---` divider if it exists. Keeping the link at the top of
  a single comment stops the long report from pushing it out of sight. Set the report's `Status:`
  to `handed-off` and regen `INDEX.md`; warn (and ask) if the doc ticket has no report (still post
  the PR-link line in that case).
- Transition to **`Review`** (match by name). This does **not** close the ticket — the reviewer
  runs `/jira-close` after merge.
- Confirm with `Ticket / Status: Review / PR link / report posted`.

Ticket: $ARGUMENTS
