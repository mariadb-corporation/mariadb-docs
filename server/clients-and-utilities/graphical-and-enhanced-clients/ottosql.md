---
description: >-
  OttoSQL is a free, open source desktop client for MariaDB on macOS, Windows,
  and Linux, with row and table editing that can be reviewed as SQL before it
  runs.
---

# OttoSQL

{% hint style="info" %}
OttoSQL is third-party software, not developed or maintained by MariaDB and not included with MariaDB Server. MariaDB doesn't test, validate, or support it. Refer to its own documentation and license terms.
{% endhint %}

[OttoSQL](https://github.com/OttoSQLApp/OttoSQL) is a desktop database client for macOS, Windows, and Linux, written in Rust and released under the GPL-3.0 license. It connects to MariaDB 10.2.22 and later (10.3.10 and later in the 10.3 series), directly, with TLS, or through an SSH tunnel. It also supports MySQL, PostgreSQL, SQLite, DuckDB, and ClickHouse.

OttoSQL includes the following features:

* Browsing, filtering, and sorting tables, and editing rows in a grid.
* Changing columns, indexes, and foreign keys. Changes to rows and tables are held as SQL statements that you can read, and run when you commit them.
* A SQL editor with autocomplete from the live schema. Stopping a query sends `KILL QUERY`.
* A view of the tables that reference a table, and the tables that it references.
* Importing CSV and TSV files, and exporting CSV, JSON, SQL, and Markdown.
* An optional AI assistant that writes SQL from a question, using your own API key or a local model. The provider receives your question, your schema, and the SQL you select. If you ask it to fix a failed query, it also receives the error message from the server.

**Links**

* [Download OttoSQL](https://ottosql.com/download/)
* [Source code](https://github.com/OttoSQLApp/OttoSQL)

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
