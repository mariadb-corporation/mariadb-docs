---
description: >-
  MariaDB Cloud AI Agents are built-in assistants for developers and DBAs: the
  Developer Agent and the DBA Agent.
hidden: true
---

<!-- DRAFT for DOCS-6592: the AI Agents page after the AI Retrieval launch, for Egor Ustinov's review. Hidden. On launch, this content replaces copilot-guide.md (URL stays /cloud-ai/copilot-guide) and this draft page is deleted. Custom (user-created) agents are removed: database knowledge bases replace them (call of 2026-10-26); the change is announced in the release notes, not on this page. Agent names and descriptions from skysql-ui-client src/composables/useAssistantChat.js @ 212a105a. Egor (2026-12-10): there is no Data Agent in production (the one on the Cloud test environment is purely internal), so it is not documented; database knowledge bases replace custom agents. -->

# AI Agents

{% hint style="info" %}
AI Agents are in Public Preview and free to use, with up to one million tokens of free usage per month per account. The free usage policy can change before general availability.
{% endhint %}

MariaDB Cloud includes built-in AI agents that help developers and DBAs get more out of MariaDB Cloud. You chat with them in the portal, in natural language.

| Agent | What it helps with |
| --- | --- |
| Developer Agent | Questions about MariaDB Cloud, MariaDB, and MySQL: connecting applications, configuring services, using the APIs, and writing SQL. |
| DBA Agent | Monitoring performance, diagnosing issues, and getting administration insights about a connected service. |

To ask questions about your own documents or database from an application, use [AI Retrieval](ai-retrieval/README.md). Your knowledge bases also appear in the agent list of the chat, so you can test them there.

<!-- Free usage hint: the agents use a token quota today (skysql-gen-ai copilot quota seed: 700000 input + 300000 output tokens = 1M, a default that an org row can override). The AI Retrieval GA PRD (Confluence Product, "MariaDB Cloud AI Retrieval - GA", Egor Ustinov, 2026-11-30; US-BIL-06, MCDEV-3471) moves agent usage to MCUs drawing from the same free tier (100 MCUs), targeted for the end of January 2027. Update this hint at GA. Egor was asked on 2026-12-14 whether production still uses the token quota; no answer yet. -->

## Open the Agent Chat

Select the sparkle icon in the header of the portal to open the agent chat. It opens as a panel on the right side of the page, and it is available on every page of the portal. Use the list at the top of the panel to choose what to chat with: the Developer Agent, the DBA Agent, or one of your knowledge bases that has the status **Ready**.

<figure><img src="../.gitbook/assets/ai-agents-chat-panel.png" alt="The sparkle icon in the portal header and the agent chat panel with its agent list open, showing the Developer Agent, the DBA Agent, and a knowledge base."><figcaption><p>The agent chat panel</p></figcaption></figure>

## Chat with a Knowledge Base

Choose a knowledge base in the list to ask it questions in plain language. For a database knowledge base, the answers come from querying it. For a document knowledge base, the answers come from its documents. Select the **Open knowledge base** icon next to the list to go to the knowledge base.

<figure><img src="../.gitbook/assets/ai-agents-kb-chat.png" alt="The agent chat panel for a document knowledge base, titled Chat with docs-status-check, with the Open knowledge base button next to the agent list and the note that the chat isn't saved."><figcaption><p>A chat with a document knowledge base</p></figcaption></figure>

A chat with a knowledge base is not saved. It is cleared when you reload the page.

A database knowledge base keeps the earlier questions of the chat, so you can ask follow-up questions. A document knowledge base does not support follow-up questions: it answers each question on its own, without the earlier questions of the chat. Ask each question in full.

<!-- Egor (2026-12-10): "No, there is no multi-turn queries support for Document KB". The AI Retrieval GA PRD (Confluence Product, "MariaDB Cloud AI Retrieval - GA", 2026-11-30) explains the code mismatch: multi-turn for Document KBs (RetrieveChunksAndGenerate, US-RET-08, MCDEV-5728) is a GA item, "consistent with Database KB multi-turn", so Database KBs already have it and the UI already sends a session key for both kinds (skysql-ui-client src/composables/useAssistantChat.ts sendDatabaseKbMessage reuses the key on follow-ups; sendDocumentKbMessage sends it ahead of the backend). Database KB sentence is from the PRD plus that code; it was not asked of Egor. UPDATE AT GA (end of January 2027): Document KBs get multi-turn, so remove the document KB limitation. Strings: src/locales/en.json copilot.kb*. -->

## Developer Agent

The Developer Agent works like a coding assistant that knows MariaDB Cloud and MariaDB. Ask it how to do something instead of searching the documentation.

You can ask questions such as:

* "What is the default storage engine in MariaDB?"
* "Show me a program that connects to MariaDB Cloud from Java."
* "How can I change the configuration of my service in MariaDB Cloud?"

The agent can also write SQL queries across several tables, create schemas, write integration code, and help with tasks such as stored procedures or loading data.

## DBA Agent

The DBA Agent helps with system information, tuning, and diagnostics. It reads the system tables and metadata of the service to answer questions about its internal state.

When you ask a question, the agent splits it into steps. Each step usually becomes an SQL statement on system tables such as those in `information_schema`, `mysql`, or `performance_schema`. The agent runs the steps and uses the results to answer.

## Connect a Data Source

The DBA Agent works on a data source: a MariaDB service in MariaDB Cloud, or another MariaDB or MySQL server.

* The default database user of a MariaDB Cloud service already has the privileges that the agent needs.
* For another server, add a data source and test the connection. Use a development or test database first. Grant the database user of the data source these privileges, replacing `your_datasource_username` with that user:

```sql
GRANT SELECT, PROCESS, SHOW VIEW, SHOW DATABASES ON *.* TO `your_datasource_username`@`%`;
GRANT CREATE, DROP, CREATE VIEW ON `sky_sys_catalog`.* TO `your_datasource_username`@`%`;
```

The agent does not need write privileges on your schemas.

### Slow Query Analysis

To let the DBA Agent analyze slow queries, turn on slow query logging. The overhead of `slow_query_log` grows with the number of queries that it logs, so start with a high `long_query_time`, set `log_slow_rate_limit`, and turn logging off when you do not need it.

In MariaDB Cloud, open Config Manager. If the service uses the default configuration, select **Create New** and change these settings:

* Set `slow_query_log` to `ON`, and `log_output` to `TABLE`. The default is `FILE`.
* Adjust `long_query_time` if needed. The default is 10 seconds. A very low value can add a lot of load. Check the global status variable `slow_queries` to tune it.

### Performance Schema

It also helps to turn on the Performance Schema.

{% hint style="warning" %}
Turning on the Performance Schema restarts the service and adds some overhead. Test the setting before you use it in production.
{% endhint %}

## Use the Agents Through the API

You can also call the built-in agents through the Copilot REST API, for example to start a chat session and send questions. See the MariaDB Cloud API reference.

<!-- TODO: link the Copilot section of the public API reference. Egor (2026-10-26): the Copilot API keeps its name; only the custom-agent endpoints (/copilot/v1/agent create, import, generate, rebuild, and so on) are deprecated and removed at AI Retrieval GA; built-in agent endpoints such as chat and sessions stay. Decide whether ai-api-guide.md stays (Egor questioned it). -->

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
