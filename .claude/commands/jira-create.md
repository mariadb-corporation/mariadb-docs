---
description: File a new MariaDB DOCS ticket (Task by default, Bug for a documentation defect) with sensible defaults; prompts only for genuine choices.
argument-hint: <free-form description of the doc work> (prefix "bug:" for a documentation defect, "epic:" for an Epic)
allowed-tools: Bash, Read, Grep, Glob, mcp__claude_ai_Atlassian_MCP__createJiraIssue, mcp__claude_ai_Atlassian_MCP__executeRead, mcp__claude_ai_Atlassian_MCP__atlassianUserInfo, mcp__claude_ai_Atlassian_MCP__getAccessibleAtlassianResources, mcp__atlassian-mariadb__createJiraIssue, mcp__claude_ai_Atlassian_Rovo__createJiraIssue, mcp__atlassian-mariadb__getJiraIssueTypeMetaWithFields, mcp__claude_ai_Atlassian_Rovo__getJiraIssueTypeMetaWithFields, mcp__atlassian-mariadb__atlassianUserInfo, mcp__claude_ai_Atlassian_Rovo__atlassianUserInfo, mcp__atlassian-mariadb__getAccessibleAtlassianResources, mcp__claude_ai_Atlassian_Rovo__getAccessibleAtlassianResources
---

# /jira-create

Run the **CREATE** procedure in `.claude/skills/jira/SKILL.md` for the description in
`$ARGUMENTS`.

- Run the skill's **Setup** connection check first.
- Issue type: **Task** by default; **Bug** if the user types `bug:` (a defect in published
  documentation only, not an improvement); **Epic** if the user types `epic:`. Narrate it. With
  no prefix, propose Bug only when the description plainly reports a documentation defect.
- Summary: derive a one-sentence summary and confirm it.
- No sprint (DOCS has none) and no status change: the ticket lands in `TODO` for triage.
- Priority: default **Major**; override only on an explicit signal.
- Create via `createJiraIssue` (project `DOCS`; markdown description); add optional fields
  only when asked. Confirm with `Ticket / Type / Priority / URL`.

Description: $ARGUMENTS
