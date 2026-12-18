---
description: List your open MariaDB DOCS tickets (assigned to you, not Done).
argument-hint: "(optional filter, e.g. a status like 'inprogress')"
allowed-tools: Read, mcp__claude_ai_Atlassian_MCP__searchJiraIssuesUsingJql, mcp__claude_ai_Atlassian_MCP__atlassianUserInfo, mcp__claude_ai_Atlassian_MCP__getAccessibleAtlassianResources, mcp__atlassian-mariadb__searchJiraIssuesUsingJql, mcp__claude_ai_Atlassian_Rovo__searchJiraIssuesUsingJql, mcp__atlassian-mariadb__atlassianUserInfo, mcp__claude_ai_Atlassian_Rovo__atlassianUserInfo, mcp__atlassian-mariadb__getAccessibleAtlassianResources, mcp__claude_ai_Atlassian_Rovo__getAccessibleAtlassianResources
---

# /jira-mine

Run the **MINE** procedure in `.claude/skills/jira/SKILL.md`.

- Run the skill's **Setup** connection check first.
- Query DOCS tickets assigned to the current user that aren't Done, newest first.
- If `$ARGUMENTS` names a status (e.g. `confirmed`, `inprogress`, `review`, `todo`) or a type
  (`bug`), add it to the JQL.
- Print a compact table: `key · type · status · summary`, grouped in board order, with
  `Confirmed` marked as ready to start.

Filter: $ARGUMENTS
