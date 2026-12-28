---
description: >-
  Querithm is a free, open-source desktop SQL IDE for Windows, macOS, and Linux
  with a SQL editor, data editing, query plans, ER diagrams, and schema and data
  compare for MariaDB.
---

# Querithm

{% hint style="info" %}
Querithm is third-party software, not developed or maintained by MariaDB and not included with MariaDB Server. MariaDB doesn't test, validate, or support it. Refer to its own documentation and license terms.
{% endhint %}

[Querithm](https://querithm.app) is a free, open-source desktop SQL IDE for Windows, macOS, and Linux. It connects to MariaDB directly or through an SSH tunnel. By default, it uses TLS and verifies the server certificate.

## Key Features

* SQL editor with autocompletion from the database schema, snippets, formatting, and a search for where a table or column is used.
* Data grid with row editing, charts, and export.
* Import from CSV, JSON, and XLSX files.
* Estimated and actual query plans, drawn as a graph.
* Entity-relationship (ER) diagrams.
* Schema compare and data compare between databases.
* Connections marked as production ask for confirmation before destructive statements, grid edits, and imports. You can make this stricter or turn it off in the settings.
* Passwords are stored in the credential store of the operating system.

## MariaDB Support

Select MySQL / MariaDB as the connection type. Querithm detects a MariaDB server from its version string. On MariaDB, Querithm:

* Uses `EXPLAIN FORMAT=JSON` for estimated plans and `ANALYZE FORMAT=JSON` for actual plans. Because `ANALYZE` runs the statement, actual plans are limited to `SELECT` and `TABLE` statements.
* Shows sessions and blocking chains in an activity monitor, which needs MariaDB 10.6 or later. Wait statistics, and canceling or terminating a session from the monitor, need `performance_schema=ON`.
* Compares schemas on MariaDB 10.5 or later.

Limitations on MariaDB:

* Accounts that sign in with the `ed25519` or `parsec` authentication plugins aren't supported.
* `SEQUENCE` objects aren't listed in the object explorer.

## Supported Databases

Besides MariaDB, Querithm connects to MySQL, PostgreSQL, SQL Server, Oracle Database, CockroachDB, TiDB, ClickHouse, SQLite, and DuckDB.

## License

Querithm is licensed under the GNU General Public License v3.0.

* [Querithm on GitHub](https://github.com/dev-taosif-net/querithm)
* [Download Querithm](https://querithm.app)

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
