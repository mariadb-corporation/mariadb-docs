---
description: >-
  MijaScope is an open-source, self-hosted tool for dashboards and saved
  questions on MariaDB, with a visual query builder and an SQL editor in the
  browser.
---

# MijaScope

{% hint style="info" %}
MijaScope is third-party software, not developed or maintained by MariaDB and not included with MariaDB Server. MariaDB doesn't test, validate, or support it. Refer to its own documentation and license terms.
{% endhint %}

[MijaScope](https://mijascope.pages.dev/) is an open-source, self-hosted tool for building dashboards from MariaDB data. It runs on a Linux server as a single executable or a Docker container, and people use it in the browser. MijaScope only reads the databases you connect.

## Key Features

* Visual query builder with filters, joins, and summaries.
* SQL editor with variables and optional clauses.
* Dashboards with tabs, filters, and 15 types of visualization. Selecting part of a chart filters the dashboard or opens the rows behind it.
* Email alerts, scheduled reports, public links, and export to Excel, PDF, and CSV.
* Access by role, folder, table, and column.
* Import of questions and dashboards from Metabase.
* Interface in 10 languages, including Arabic with a right-to-left layout.

## MariaDB Support

Select MySQL or MariaDB as the database type. An account with the `SELECT` privilege is enough. On MariaDB, MijaScope:

* Starts each session with `SET SESSION TRANSACTION READ ONLY`, and refuses statements that write, such as `UPDATE`, `DELETE`, and `SELECT ... INTO OUTFILE`.
* Sets `max_statement_time` for each session, so the server stops a query that runs over the time limit.
* Accepts common table expressions and window functions in the SQL editor.

Limitations on MariaDB:

* Accounts that sign in with the `ed25519` or `parsec` authentication plugins aren't supported.
* Queries that contain an executable comment, such as `/*M! ... */`, are refused.

## Supported Databases

Besides MariaDB, MijaScope connects to MySQL, PostgreSQL, and SQLite. The visual query builder works with MariaDB and MySQL.

## License

MijaScope is licensed under the MIT License.

* [MijaScope on GitHub](https://github.com/XJOC/mijhar)
* [Installation guide](https://github.com/XJOC/mijhar/blob/main/docs/deploy/install.md)

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
