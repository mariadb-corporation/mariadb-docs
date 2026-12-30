---
description: >-
  DuckDB embedded in MariaDB Server as a storage engine, giving columnar,
  vectorized analytical query execution next to your transactional tables.
---

# DuckDB Storage Engine

{% hint style="info" %}
The DuckDB storage engine is **stable** from version 2.0.1, released in December 2026; the current release is 2.0.1-2. It is a separate plugin, built outside the server. Packages are published for MariaDB 11.4.14, 11.8.10, 12.3.4, and 13.2.1.

Earlier gamma versions of the engine were built into the server packages of MariaDB 11.4.13, 11.8.9, 12.3.3, 13.0.2, and 13.1.1.
{% endhint %}

The DuckDB storage engine embeds [DuckDB](https://duckdb.org/) — a columnar, vectorized, in-process analytical engine — inside MariaDB Server as a loadable plugin (`ha_duckdb.so`). Tables created with `ENGINE=DuckDB` store their data in DuckDB's own columnar format, and queries against them are executed by DuckDB. A single `SELECT` can join a `DuckDB` table with an `InnoDB` table, so analytical and transactional data live in one server, behind one SQL interface and one client protocol.

MariaDB Server keeps ownership of metadata, parsing, privileges, and the client protocol. DuckDB owns data storage, analytical execution, and its own MVCC transactions.

The engine draws on Alibaba's [AliSQL](https://github.com/alibaba/AliSQL) DuckDB integration, rewritten against MariaDB's handler API and plugin system. Version 2.0.1 of the engine embeds upstream DuckDB 2.0.1. Its source is the [duckdb-engine](https://github.com/drrtuy/duckdb-engine) repository.

## Use Cases

* **Hybrid transactional and analytical processing** — InnoDB serves the transactional workload, DuckDB serves analytics, in the same server.
* **Ad hoc analytical queries** — joins, aggregations, and window functions over large data sets without exporting to a separate system.
* **Removing ETL steps** — the analytical engine runs in process, so there is no separate cluster and no data movement pipeline.
* **Loading and exporting files** — Parquet, CSV, and JSON files can be loaded into and exported from DuckDB tables with SQL functions.

## Availability and Requirements

The plugin builds only on 64-bit Linux, on `x86_64` and `aarch64`. There is no Windows, macOS, or 32-bit build. The published packages are for `x86_64` only; on `aarch64`, [build the plugin from source](#building-from-source).

The plugin is bound to the server version it was built against, so the plugin package requires the server package of exactly the same version.

## Installing

The engine is not part of the `mariadb-server` package, and its packages are not in the MariaDB package repositories. Download the package that matches your server version exactly from the [duckdb-engine releases page](https://github.com/drrtuy/duckdb-engine/releases/latest). Each release has a DEB package for Ubuntu 24.04, an RPM package for RHEL 10 and compatible distributions, and a `.tar.gz` archive, each with a `.sha256` checksum file.

{% tabs %}
{% tab title="DEB Packages" %}
For example, for MariaDB 11.8.10:

```sh
sha256sum -c mariadb-plugin-duckdb-11.8.10-2.0.1-2+maria.ubu2404_amd64.deb.sha256
sudo apt install ./mariadb-plugin-duckdb-11.8.10-2.0.1-2+maria.ubu2404_amd64.deb
sudo systemctl restart mariadb
```

The package installs `/etc/mysql/mariadb.conf.d/duckdb.cnf`, which loads the plugin at startup.
{% endtab %}

{% tab title="RPM Packages" %}
For example, for MariaDB 11.8.10:

```sh
sha256sum -c MariaDB-plugin-duckdb-11.8.10_2.0.1-2.el10.x86_64.rpm.sha256
sudo dnf install ./MariaDB-plugin-duckdb-11.8.10_2.0.1-2.el10.x86_64.rpm
sudo systemctl restart mariadb
```

The package installs `/etc/my.cnf.d/duckdb.cnf`, which loads the plugin at startup.
{% endtab %}
{% endtabs %}

The `duckdb.cnf` file loads the storage engine and its SQL functions with `plugin-load-add` lines, and sets `duckdb-allow-run-in-duckdb=OFF`.

{% hint style="warning" %}
The shipped configuration keeps [`run_in_duckdb()`](#running-duckdb-sql-directly) disabled. Enabling it gives any account with the `SUPER` privilege unrestricted access to DuckDB, local files, and the network. The [purpose-built functions](#loading-and-exporting-files) cover loading and exporting files without it.
{% endhint %}

### Verifying the Installation

```sql
SHOW ENGINES;
```

The output includes a `DUCKDB` row with `Support` set to `YES`. The embedded DuckDB version is reported as a status variable:

```sql
SHOW STATUS LIKE 'Duckdb_version';
```

### Upgrading From a Gamma Version

An existing `duckdb.db` from a gamma version opens in 2.0.1 as is; no export or re-import is needed. The reverse doesn't work: an older version of the engine can't open a database file made by a newer DuckDB, so back up the file before upgrading if you might need to downgrade.

{% hint style="warning" %}
Before version 2.0.1, `TIMESTAMP` values written through the batch path (the default, `duckdb_dml_in_batch=ON`) were stored as the session's local time read as UTC. After the upgrade, those rows read back shifted by the writer's UTC offset. Check `TIMESTAMP` columns of existing DuckDB tables after upgrading.
{% endhint %}

### First Table

```sql
CREATE DATABASE analytics;
USE analytics;

CREATE TABLE orders (
  id BIGINT NOT NULL AUTO_INCREMENT,
  amount DECIMAL(15,2),
  created_at DATETIME,
  PRIMARY KEY (id)
) ENGINE=DuckDB DEFAULT CHARSET=utf8mb4;

INSERT INTO orders (amount, created_at) VALUES (199.99, NOW()), (299.50, NOW());

SELECT SUM(amount) FROM orders;
```

Two defaults shape that statement:

* `duckdb_require_primary_key` is `ON`, so a DuckDB table needs a primary key.
* DuckDB stores all strings as UTF-8, so columns must use `utf8mb4`, `utf8mb3`, `utf8`, or `ascii`. Other character sets are rejected at DDL time.

## How Queries Are Executed

The engine adds a `select_handler`, so a `SELECT` that touches a DuckDB table is handed to DuckDB whole rather than being executed row by row.

MariaDB Server parses, resolves, and authorizes the statement first. The engine then passes the original statement text to DuckDB, which parses it once with a MariaDB SQL dialect and executes the resulting syntax tree. The dialect understands MariaDB-specific syntax — `GROUP BY ... WITH ROLLUP`, `CONVERT(expr, type)`, `STRAIGHT_JOIN`, `REGEXP`, `RLIKE`, `LIMIT offset, count`, and `DISTINCTROW` — and ignores optimizer hints such as `FORCE INDEX` and `SQL_NO_CACHE`. DuckDB's optimizer then chooses join order and drives hashing, aggregation, and sorting.

The dialect implements a fixed profile of MariaDB syntax. It does not follow the session's `sql_mode`, except for the quoting rules of `ANSI_QUOTES` and `NO_BACKSLASH_ESCAPES`.

Pushdown is declined, and the statement falls back to a row-by-row table scan, when any of the following applies:

* The statement is neither a `SELECT` nor an `INSERT ... SELECT`.
* The statement is an `INSERT ... SELECT` whose target is a DuckDB table.
* The statement is an `INSERT ... SELECT` with `ON DUPLICATE KEY UPDATE` or `RETURNING`.
* The query references no DuckDB table.
* The query uses `FOR SYSTEM_TIME` or reads an invisible column.
* The query is a `UNION`, `EXCEPT`, or `INTERSECT` executed as a prepared statement.
* The query is a single `SELECT` that MariaDB marks as having side effects: user variable reads and assignments, system variable reads, `LAST_INSERT_ID()`, `BENCHMARK()`, `SLEEP()`, `LOAD_FILE()`, locking functions, `SELECT ... INTO`, and the `PROCEDURE` clause.
* The query text contains a token that DuckDB would read differently from MariaDB Server:
  * a double-quoted string while `ANSI_QUOTES` is off, such as `WHERE product = "MariaDB mug"`;
  * an executable comment (`/*! ... */`, `/*M! ... */`) or a `#` comment;
  * a backslash escape that the two parsers would read differently;
  * an unquoted non-ASCII word, or non-ASCII text when the client character set is not UTF-8.

The fallback path is not guaranteed to support every query. Once DuckDB has accepted a statement, an error while parsing, binding, or executing it is returned to the client; the statement is not retried through MariaDB Server.

{% hint style="warning" %}
The side-effect check applies only to a single `SELECT`. A `UNION`, `EXCEPT`, or `INTERSECT` that reads or assigns a user variable or calls a function such as `SLEEP()` is still pushed down to DuckDB.
{% endhint %}

`UPDATE` and `DELETE` on a single table with a simple `WHERE` clause are also pushed down as whole statements.

### Cross-Engine Queries

When one `SELECT` mixes engines, the entire query still goes to DuckDB. DuckDB cannot find the non-DuckDB tables in its catalog, so a replacement scan callback redirects them back into MariaDB Server: a cooperative fiber on a background connection runs a synthetic `SELECT` of only the needed columns, with the relevant part of the `WHERE` clause applied, and streams the rows into DuckDB in vector-sized batches.

```sql
SELECT d.id, d.amount, i.name
  FROM analytics.orders d      -- ENGINE=DuckDB
  JOIN inventory.products i    -- ENGINE=InnoDB
    ON d.product_id = i.id
 WHERE d.amount > 1000;
```

Because the external scan runs through the full server pipeline, the MariaDB optimizer picks the access path for the InnoDB side, including index access and index condition pushdown. Only the DuckDB side of the query is parallelized; each external table is produced by a single fiber.

The fiber runs in its own transaction, so uncommitted changes made by the current session in other engines are not visible to it. Set the session variable `duckdb_cross_engine_ryow` to `ON` to read your own writes instead: external tables are then read directly through the parent transaction, at the cost of losing index access and index condition pushdown for those tables.

## Supported Operations

* **DDL** — `CREATE TABLE`, `DROP TABLE`, `ALTER TABLE`, `RENAME TABLE`, `TRUNCATE`, and `DROP DATABASE`. `ALTER TABLE ... ENGINE=DuckDB` converts an existing table.
* **`INSERT`, `UPDATE`, `DELETE`** — translated to DuckDB SQL, either per row or in batches.
* **`SELECT`** — pushed down whole, including aggregations, joins, window functions, common table expressions, `UNION`, `EXCEPT`, and `INTERSECT`.
* **`AUTO_INCREMENT`** — supported in `CREATE TABLE`, backed by a DuckDB sequence named `mdb_autoinc_`*`table`*. Values are handed out from a cached range. When the range runs out, the engine reserves a new block of `duckdb_autoinc_cache_size` values from the sequence (or more, if a single statement needs more), and drops any values left in the old range, so gaps are normal. Adding an `AUTO_INCREMENT` column with `ALTER TABLE`, or converting a table that has one, fails with `ER_TABLE_CANT_HANDLE_AUTO_INCREMENT`.
* **Column defaults** — literal and expression defaults are forwarded to DuckDB. A default that reads a MariaDB sequence (`NEXT VALUE FOR`) is not forwarded; MariaDB Server evaluates it and supplies the value, and the statement raises a note.
* **Row-based replication** into DuckDB tables. See [Limitations](#limitations).
* **File loading and export** — see [Loading and Exporting Files](#loading-and-exporting-files).
* **`run_in_duckdb()`** — executes a statement in DuckDB directly. See [Running DuckDB SQL Directly](#running-duckdb-sql-directly).

Indexes are accepted in DDL but are not created in DuckDB, and the engine reports no index capabilities to the optimizer, so they give no access paths. Only the `NOT NULL` constraints that a `PRIMARY KEY` implies reach the DuckDB table.

{% hint style="warning" %}
A `PRIMARY KEY` or `UNIQUE` index on a DuckDB table is therefore **not enforced**. Two rows with the same primary key value are accepted, and a row level `UPDATE` or `DELETE`, which locates rows by the first key's columns, then affects both.
{% endhint %}

The primary key is still needed for that row lookup, which is why `duckdb_require_primary_key` defaults to `ON`.

## Data Type Mapping

| MariaDB type | DuckDB type |
| --- | --- |
| `TINYINT`, `SMALLINT`, `MEDIUMINT`, `INT`, `BIGINT` | `TINYINT`, `SMALLINT`, `INTEGER`, `INTEGER`, `BIGINT` (`U`-prefixed when `UNSIGNED`) |
| `FLOAT`, `DOUBLE` | `FLOAT`, `DOUBLE` |
| `DECIMAL(p,s)` with *p* ≤ 38 | `DECIMAL(p,s)` |
| `DECIMAL(p,s)` with *p* > 38 | `DOUBLE`, or `DECIMAL(38,s)` when `duckdb_use_double_for_decimal` is `OFF` |
| `DATE` | `DATE` |
| `TIME` | `TIME` |
| `DATETIME` | `DATETIME` |
| `TIMESTAMP` | `TIMESTAMPTZ` |
| `YEAR` | `INTEGER` |
| `CHAR`, `VARCHAR`, `TINYTEXT`, `TEXT`, `MEDIUMTEXT`, `LONGTEXT`, `JSON` | `VARCHAR` with a mapped collation |
| `BINARY`, `VARBINARY`, `TINYBLOB`, `BLOB`, `MEDIUMBLOB`, `LONGBLOB` | `BLOB` |
| `ENUM`, `SET` | `VARCHAR` |
| `BIT`, `GEOMETRY` types | `BLOB` |
| `UUID` | `UUID` |

### Time Zones

A `TIMESTAMP` is stored as an instant (`TIMESTAMPTZ`), and the session's `time_zone` is passed to DuckDB as a proper time zone, including `SYSTEM` with its daylight saving time rules. Pushed-down `UNIX_TIMESTAMP()` and time comparisons follow MariaDB's rules for daylight saving time changes.

Two differences remain: DuckDB casts and `CONVERT_TZ()` resolve skipped and repeated local times their own way, and a pushed-down `UNIX_TIMESTAMP()` of a fractional value returns `BIGINT` where MariaDB Server returns `DECIMAL`.

### Character Sets and Collations

Each `VARCHAR` column carries a DuckDB collation derived from its MariaDB collation:

| MariaDB collation | DuckDB collation |
| --- | --- |
| `_bin` | `POSIX` (byte comparison) |
| `_ai_ci` (accent and case insensitive) | `NOCASE.NOACCENT` |
| `utf8mb4_general_ci`, `utf8mb4_unicode_ci`, and the matching `utf8mb3` collations | `NOCASE.NOACCENT` |
| `_as_ci` (accent sensitive, case insensitive) | `NOCASE` |
| `_as_cs` (accent and case sensitive) | `POSIX` |

The mapping follows the weight levels each collation compares on, not its name. `utf8mb4_general_ci` and `utf8mb4_unicode_ci` compare on primary weights only, so they are accent insensitive as well as case insensitive, and `'a' = 'á'` is true in both MariaDB Server and DuckDB.

DuckDB's `NOCASE` and `NOACCENT` are simple transformations — lowercasing and stripping diacritics — not the Unicode Collation Algorithm weight tables MariaDB uses. Comparison and sort results can therefore differ from the same query on an InnoDB table, particularly for non-ASCII text: German `ß`, Turkish dotted and dotless `i`, and ligatures such as `æ` are the usual examples. `_as_cs` collations sort by UTF-8 byte value rather than by collation weight, which changes `ORDER BY` results.

Set the session variable `duckdb_force_no_collation` to `ON` to disable collation pushdown and compare as bytes.

## Transactions and Concurrency

The whole server shares one DuckDB instance and one database file, `duckdb.db`, in the data directory. Each connection gets its own DuckDB connection and transaction, with MVCC-isolated reads.

The engine takes no MariaDB table level locks, so concurrency is DuckDB's: several sessions can write at once, inserts never conflict with each other, and DuckDB's optimistic concurrency control raises a conflict error when two transactions update or delete the same row, failing the second one. The shared buffer pool means one large scan can evict pages another session is using.

Transactions are coordinated through MariaDB's transaction layer: `COMMIT` and `ROLLBACK` are passed on to DuckDB. `XA PREPARE` is rejected.

{% hint style="warning" %}
With the default `duckdb_dml_in_batch=ON`, `INSERT`, `UPDATE`, and `DELETE` statements are buffered and applied to DuckDB at commit. A write is therefore not visible to a later read in the same transaction. Set `duckdb_dml_in_batch=OFF` for read-after-write behavior inside a transaction, at a cost in write throughput.
{% endhint %}

## Loading and Exporting Files

The plugin package registers SQL functions that load files into DuckDB tables, export tables to files, and maintain the database file. Each function builds a fixed DuckDB statement from its arguments, so these tasks don't need [`run_in_duckdb()`](#running-duckdb-sql-directly).

| Function | Returns | Requires |
| --- | --- | --- |
| `duckdb_load_parquet(table, path)`, `duckdb_load_csv(table, path)`, `duckdb_load_json(table, path)` | Rows loaded | `duckdb_allow_file_io=ON`, global `FILE`, and `INSERT` on the table |
| `duckdb_export_parquet(table, path)`, `duckdb_export_csv(table, path)`, `duckdb_export_json(table, path)` | Rows written | `duckdb_allow_file_io=ON`, global `FILE`, and `SELECT` on the table |
| `duckdb_export_database(dir)` | | `duckdb_allow_file_io=ON`, `FILE`, and `SUPER` |
| `duckdb_checkpoint([force])` | Database file size before and after | `SUPER` |
| `duckdb_analyze([table])` | | `SUPER` without an argument; `SELECT` and `INSERT` on the table with one |
| `duckdb_file_size()` | Size of the database file in bytes | `SUPER` |
| `duckdb_setting(name)` | Value of a DuckDB setting | `SUPER` |
| `duckdb_loaded_extensions()` | Loaded DuckDB extensions | `SUPER` |

```sql
SELECT duckdb_load_parquet('taxi.trips', '/data/yellow_tripdata_2024-01.parquet');
```

The file is read and written inside the server process, as the operating system account running `mariadbd`. The rules:

* The target table must be an existing `ENGINE=DuckDB` table.
* Local paths must be absolute, must not contain a `..` component, and must pass [`secure_file_priv`](../../server-management/variables-and-modes/server-system-variables.md#secure_file_priv). Because `secure_file_priv` is empty by default, set it on any server that enables `duckdb_allow_file_io`.
* A load path can be a glob pattern in the file name, such as `/data/*.parquet`.
* Exports never overwrite an existing file or directory.
* If the plugin is built with DuckDB's `httpfs` extension, as the published packages are, loads can also read `https://`, `http://`, and `s3://` URLs that start with an entry of `duckdb_remote_url_prefixes`. The list is empty by default, which disables remote reads. Write each entry with a trailing slash, such as `https://example.com/data/`. HTTP redirects are not checked against the list.
* All functions except `duckdb_setting()`, `duckdb_file_size()`, and `duckdb_loaded_extensions()` are refused inside an open transaction, because they run on their own DuckDB connection.
* Rows loaded by these functions are not written to the binary log, and statements that call them are unsafe for statement-based logging.

There is no import counterpart to `duckdb_export_database()`, because an imported table would exist only in DuckDB, without a MariaDB table definition.

## Running DuckDB SQL Directly

The plugin package also registers the `run_in_duckdb()` function, which sends one statement straight to the embedded DuckDB instance and returns DuckDB's rendering of the result as a string:

```sql
SELECT run_in_duckdb('SELECT * FROM pragma_database_size()');
```

{% hint style="danger" %}
`run_in_duckdb()` runs arbitrary DuckDB SQL in process, as the server's operating system user, against the single shared DuckDB instance. DuckDB applies no access control of its own, so a caller can read and write any DuckDB table regardless of MariaDB grants, read and write local files, reach the network, attach other databases, and change global DuckDB settings. Neither the `FILE` privilege nor `secure_file_priv` applies to this I/O.

The function is gated by two coarse checks: `duckdb_allow_run_in_duckdb` must be `ON`, and the caller must hold the `SUPER` privilege. The variable defaults to `OFF`, and the `duckdb.cnf` file shipped with the plugin package leaves it `OFF`. Treat the function as a host-level capability, turn it off unless it is needed, and do not enable it on shared or multitenant servers.
{% endhint %}

With the variable `OFF`, a call fails with `ER_OPTION_PREVENTS_STATEMENT`. With it `ON`, a caller without `SUPER` gets an access denied error.

## Quack Protocol

[Quack](https://github.com/duckdb/duckdb-quack) is DuckDB's client/server protocol: a DuckDB client attaches a remote DuckDB database over HTTPS and runs SQL there. The engine can serve its DuckDB tables over Quack, with MariaDB accounts, roles, and grants deciding who may connect and what they may read ([MDEV-41383](https://jira.mariadb.org/browse/MDEV-41383)).

Quack is off by default. To turn it on, set these options at startup:

```ini
[mysqld]
duckdb-quack-enabled=ON
duckdb-quack-bind-address=127.0.0.1
duckdb-quack-port=9494
duckdb-quack-ssl-cert=/etc/mysql/quack-cert.pem
duckdb-quack-ssl-key=/etc/mysql/quack-key.pem
```

The listener uses TLS only, so a certificate and an unencrypted private key are required. It starts once the server is fully up, and doesn't start with `--skip-grant-tables` or without a certificate and key; the engine works as before either way.

The status variables `Duckdb_quack_running`, `Duckdb_quack_endpoints`, and `Duckdb_quack_ssl_fingerprint` report whether the listener runs, where it listens, and the certificate fingerprint that clients pin. A DuckDB client connects with a MariaDB account:

```sql
ATTACH 'quack:db.example.com:9494' AS r
  (TOKEN 'user:password', SSL_FINGERPRINT '<Duckdb_quack_ssl_fingerprint>');
SELECT * FROM r.analytics.orders;
```

What a Quack session can do:

* Run read-only queries — a single `SELECT`, `EXPLAIN` of one, and `BEGIN`, `COMMIT`, and `ROLLBACK` — over base DuckDB tables. Table functions, `SHOW`, `DESCRIBE`, and functions outside an allow-list of deterministic functions are refused.
* Read a table only with the matching MariaDB `SELECT` privilege, on the table or on the columns read. The catalog a client sees lists only the tables it can read.
* Not read MariaDB tables of other engines. Cross-engine queries are refused over Quack.

Quack sessions are not MariaDB connections: they are not in the process list and can't be ended with `KILL`. A session whose transaction stays open longer than `duckdb_quack_max_transaction_seconds` is closed. With `duckdb_log_options=DUCKDB_QUACK`, logins, session ends, and refused statements are written to the error log.

## Managing the Database File

All DuckDB tables share one file, and dropping a table or deleting rows frees blocks for reuse without shrinking the file. `VACUUM` in DuckDB only refreshes statistics; it does not compact storage. A checkpoint flushes the write-ahead log and merges row groups that hold many deleted rows, which reuses space inside the file. It shrinks the file only when the free blocks form a contiguous run at its end, which is rarely true on a busy server.

To check space use and run a checkpoint:

```sql
SELECT duckdb_file_size();
SELECT duckdb_checkpoint();
```

`duckdb_checkpoint()` fails while other transactions are running; `duckdb_checkpoint(1)` runs `FORCE CHECKPOINT`, which waits for them.

The reliable way to reclaim space is to export the database, remove the file, and import it again. Export with `duckdb_export_database()`:

```sql
SELECT duckdb_export_database('/var/tmp/duckdb_export');
```

Then stop the server, delete `duckdb.db` from the data directory, start the server, and import. Importing needs `run_in_duckdb()`:

```sql
SELECT run_in_duckdb('IMPORT DATABASE ''/var/tmp/duckdb_export''');
```

`duckdb_checkpoint_threshold` controls how large the write-ahead log grows before an automatic checkpoint runs.

## System Variables

The plugin adds the following variables. Scope `Global` variables are set for the whole server; `Session` variables can be changed per connection. Read-only variables can be set only at startup.

| Variable | Scope | Type | Default | Description |
| --- | --- | --- | --- | --- |
| `duckdb_memory_limit` | Global | Bytes | `0` | Memory DuckDB may use. `0` sizes it automatically as 80% of physical memory minus `innodb_buffer_pool_size_max`, with a 1 GB floor. |
| `duckdb_max_threads` | Global | Integer | `0` | DuckDB execution threads. `0` uses DuckDB's own default. |
| `duckdb_async_threads` | Global | Integer | `0` | DuckDB asynchronous I/O threads. `0` runs I/O tasks on the query threads. |
| `duckdb_temp_directory` | Global, read only | String | `duckdb_tmp` in the data directory | Directory DuckDB spills to. DuckDB can only enforce its memory limit if it has spill space. |
| `duckdb_max_temp_directory_size` | Global | Bytes | `0` | Cap on spill space. `0` means 90% of the space available. |
| `duckdb_checkpoint_threshold` | Global | Bytes | `268435456` (256 MB) | Write-ahead log size that triggers an automatic checkpoint. |
| `duckdb_require_primary_key` | Global | Boolean | `ON` | Reject `CREATE TABLE` and `ALTER TABLE` without a primary key. |
| `duckdb_use_double_for_decimal` | Global | Boolean | `ON` | Store `DECIMAL` with precision above 38 as `DOUBLE` instead of clamping to `DECIMAL(38,s)`. |
| `duckdb_dml_in_batch` | Global | Boolean | `ON` | Buffer `INSERT`, `UPDATE`, and `DELETE` and apply them at commit. |
| `duckdb_copy_ddl_in_batch` | Global | Boolean | `ON` | Use batch inserts when a DDL statement copies a table. |
| `duckdb_update_modified_column_only` | Global | Boolean | `ON` | Send only changed columns in an `UPDATE`. |
| `duckdb_autoinc_cache_size` | Global | Integer | `1000` | Number of `AUTO_INCREMENT` values reserved from the backing sequence each time the cached range is refilled. |
| `duckdb_appender_allocator_flush_threshold` | Global | Bytes | `67108864` (64 MB) | Batch memory at which the appender allocator is flushed. |
| `duckdb_scheduler_process_partial` | Global | Boolean | `ON` | Process tasks partially before rescheduling them. |
| `duckdb_use_direct_io` | Global, read only | Boolean | `OFF` | Use direct I/O for DuckDB data files. |
| `duckdb_allow_run_in_duckdb` | Global | Boolean | `OFF` | Allow `run_in_duckdb()`, which also requires `SUPER`. The packaged `duckdb.cnf` sets it to `OFF`. |
| `duckdb_allow_file_io` | Global | Boolean | `OFF` | Allow the `duckdb_load_*`, `duckdb_export_*`, and `duckdb_export_database()` functions to access files. They also require the `FILE` privilege. |
| `duckdb_remote_url_prefixes` | Global | String | empty | Comma-separated `https://`, `http://`, or `s3://` URL prefixes the `duckdb_load_*` functions may read from. Empty disables remote reads. |
| `duckdb_log_options` | Global | Set | empty | What to write to the error log: `DUCKDB_QUERY`, `DUCKDB_QUERY_RESULT`, `DUCKDB_QUACK`. |
| `duckdb_quack_enabled` | Global, read only | Boolean | `OFF` | Serve DuckDB tables over the Quack protocol. |
| `duckdb_quack_bind_address` | Global, read only | String | `127.0.0.1` | Comma-separated addresses the Quack listener binds to, one socket each. |
| `duckdb_quack_port` | Global, read only | Integer | `0` | Quack listener port. `0` picks any free port; see `Duckdb_quack_endpoints`. |
| `duckdb_quack_ssl_cert` | Global, read only | String | empty | PEM certificate of the Quack listener. Required. |
| `duckdb_quack_ssl_key` | Global, read only | String | empty | Unencrypted PEM private key of the Quack listener. Required. |
| `duckdb_quack_max_connections` | Global, read only | Integer | `64` | Concurrent Quack client connections. More are refused. |
| `duckdb_quack_max_sessions` | Global, read only | Integer | `256` | Open Quack sessions. More logins are refused. |
| `duckdb_quack_max_transaction_seconds` | Global, read only | Integer | `300` | A Quack session whose transaction stays open longer is closed. |
| `duckdb_quack_max_heartbeat_seconds` | Global, read only | Integer | `300` | Longest heartbeat lease a Quack client may ask for. |
| `duckdb_quack_acl_queue_size` | Global | Integer | `64` | Quack authorization requests that may wait. More are denied; `0` denies all. |
| `duckdb_quack_acl_timeout_ms` | Global | Integer | `5000` | How long a Quack authorization request may wait, in milliseconds. Longer ones are denied; `0` denies all. |
| `duckdb_quack_bridge_test` | Global, read only | Boolean | `OFF` | Enable the `QUACK_BRIDGE_TEST()` function. For tests only. |
| `duckdb_cross_engine_ryow` | Session | Boolean | `OFF` | Read your own uncommitted writes from non-DuckDB tables in cross-engine queries, giving up index access for them. |
| `duckdb_force_no_collation` | Session | Boolean | `OFF` | Disable collation pushdown and compare strings as bytes. |
| `duckdb_explain_output` | Session | Enum | `PHYSICAL_ONLY` | DuckDB `EXPLAIN` detail: `ALL`, `OPTIMIZED_ONLY`, or `PHYSICAL_ONLY`. |
| `duckdb_disabled_optimizers` | Session | Set | empty | DuckDB optimizer rules to disable, such as `JOIN_ORDER` or `FILTER_PUSHDOWN`. Intended for diagnosis. |
| `duckdb_merge_join_threshold` | Session | Integer | `4611686018427387904` | Row count above which a merge join is preferred. |

List the current values with:

```sql
SHOW VARIABLES LIKE 'duckdb%';
```

## Status Variables

| Variable | Description |
| --- | --- |
| `Duckdb_version` | Version of the embedded DuckDB library. |
| `Duckdb_rows_insert`, `Duckdb_rows_update`, `Duckdb_rows_delete` | Rows written through the per row path. |
| `Duckdb_rows_insert_in_batch`, `Duckdb_rows_update_in_batch`, `Duckdb_rows_delete_in_batch` | Rows written through the batch path. |
| `Duckdb_commit`, `Duckdb_rollback` | DuckDB transactions committed and rolled back. |
| `Duckdb_quack_running` | Whether the Quack listener is running. |
| `Duckdb_quack_endpoints` | Comma-separated `host:port` endpoints of the Quack listener. |
| `Duckdb_quack_ssl_fingerprint` | Fingerprint of the Quack listener's certificate, which clients pin with `SSL_FINGERPRINT`. |
| `Duckdb_quack_sessions` | Open Quack sessions. |
| `Duckdb_quack_logins`, `Duckdb_quack_logins_refused`, `Duckdb_quack_connections_refused` | Quack logins accepted and refused, and connections refused, since server start. |
| `Duckdb_quack_statements`, `Duckdb_quack_statements_refused` | Statements run and refused over Quack since server start. |
| `Duckdb_quack_acl_timeouts`, `Duckdb_quack_limit_refusals`, `Duckdb_quack_sessions_evicted` | Authorization timeouts, refusals because a limit was reached, and sessions closed by the server, since server start. |

## Performance

TPC-H at scale factor 10 (about 11 GB of raw data, 86.6 million rows, 60 million of them in `lineitem`) on an Intel Core i7-13700H with 64 GB of RAM and an NVMe SSD, running MariaDB 11.4.14 with embedded DuckDB 2.0.0, the default `duckdb_memory_limit`, and 20 threads:

| Metric | Result |
| --- | --- |
| Loading the data set from Parquet files | 33 seconds |
| All 22 TPC-H queries, warm | 3.75 seconds |

The same queries took 4.30 seconds with DuckDB 1.5.2. Each query also pays a fixed cost of roughly 40 ms for connection and pushdown setup, which dominates the cheapest queries and is negligible on the heavy ones.

## Limitations

Statement and syntax limitations:

* **`PRIMARY KEY` and `UNIQUE` indexes are not enforced.** They are recorded by MariaDB but not created in DuckDB, so duplicate values are accepted.
* **Temporary tables** are not supported. `CREATE TEMPORARY TABLE ... ENGINE=DuckDB` fails with `Table storage engine 'DUCKDB' does not support the create option 'TEMPORARY'`.
* **Partitioning** is not supported, in `CREATE TABLE` or in `ALTER TABLE`.
* **`XA PREPARE`** is not supported.
* **Invisible columns** are not supported, which also rules out features built on them, such as system versioned tables.
* **Generated columns** are not supported.
* **Strict `GROUP BY`** — DuckDB rejects a selected column that is neither grouped nor aggregated, whatever `sql_mode` allows.
* **`ALTER TABLE ... ALTER COLUMN DROP DEFAULT`** is not propagated to the DuckDB catalog.
* **Tables without a primary key**, allowed only with `duckdb_require_primary_key=OFF`: a row-by-row `UPDATE` or `DELETE`, as used with triggers or on a replica, skips rows that contain `NULL` values and changes every copy of a duplicate row.

Replication limitations:

* **Row-based replication into DuckDB tables requires `binlog_row_image=FULL`** on the primary, which is the default. A replica rejects `UPDATE` events with a partial row image (`MINIMAL`, `NOBLOB`, `FULL_NODUP`).
* A replica does not detect missing or conflicting rows (`slave_exec_mode=STRICT` is not enforced), and replication into DuckDB tables is not crash-safe.

Query pushdown limitations:

* An **unquoted column alias that is a DuckDB reserved word** — `SELECT expr year` — is a parser error. Quote the alias with backticks.
* **`TIMESTAMPDIFF()`** is not translated and fails. Use `UNIX_TIMESTAMP()` arithmetic instead.
* Some functions have no DuckDB equivalent or differ in syntax — `GROUP_CONCAT()`, `DATE_FORMAT()`, `FORMAT()`, `JSON_CONTAINS()` with three arguments, `FOUND_ROWS()`, and `LAST_INSERT_ID()` among them.

Function semantics are otherwise aligned by compatibility overrides registered in DuckDB at startup, covering byte oriented `LENGTH()` and `OCTET_LENGTH()`, `ASCII()`, `ORD()`, `HEX()`, `OCT()`, `BIN()`, `LOCATE()`, `MID()`, `ADDTIME()`, `SUBTIME()`, `LTRIM()`, `RTRIM()`, the `REGEXP_*` functions, `WEEK()` and `YEARWEEK()` modes, `TO_DAYS()`, `DAYOFWEEK()`, and `WEEKDAY()`.

A maintained compatibility matrix is published in the engine repository, at [`docs/mariadb-duckdb-incompatibilities.md`](https://github.com/drrtuy/duckdb-engine/blob/v2.0.1-2/docs/mariadb-duckdb-incompatibilities.md).

## Building From Source

The engine is built outside the server tree, against an installed MariaDB Server and its development files: the `MariaDB-devel` package on RPM systems or `libmariadb-dev` on DEB systems, of the same version as the server. Those packages contain everything a plugin build needs from MariaDB 11.4.14, 11.8.10, 12.3.4, 13.1.2, and 13.2.1 ([MDEV-40608](https://jira.mariadb.org/browse/MDEV-40608)). The plugin is bound to the server version it is built against.

To build packages for an installed server, use [MariaDB Foundry](https://github.com/MariaDB/foundry), which has a `duckdb` target. From an empty build directory:

```sh
cmake -DRPM=1 -P /path/to/foundry/run.cmake /path/to/foundry/duckdb
```

To build from the engine repository, use its helper script:

```sh
git clone --recurse-submodules -b v2.0.1-2 https://github.com/drrtuy/duckdb-engine.git
cd duckdb-engine

# Install build dependencies (requires root)
./build.sh -D

# Build only
./build.sh -t RelWithDebInfo -c

# Build a DEB, RPM, or tar.gz package
./build.sh -t RelWithDebInfo -p deb
```

{% hint style="warning" %}
When `build.sh` installs the plugin into the server, it deletes and re-creates the data directory unless you pass `-n`.
{% endhint %}

## See Also

* [DuckDB documentation](https://duckdb.org/docs/) — the embedded engine's own reference, including its collation limitations, concurrency model, and storage layout.
* [duckdb-engine](https://github.com/drrtuy/duckdb-engine) — engine source, `README.md`, and design notes, including the [security model](https://github.com/drrtuy/duckdb-engine/blob/v2.0.1-2/docs/security-model.md), the [Quack integration](https://github.com/drrtuy/duckdb-engine/blob/v2.0.1-2/Quack.MD), and dataset tutorials.
* [MDEV-39234](https://jira.mariadb.org/browse/MDEV-39234) — feature ticket for the engine.
* [DuckDB Storage Engine for MariaDB: When the Sea Lion Learns to Quack](https://mariadb.org/duckdb-storage-engine-for-mariadb-when-the-sea-lion-learns-to-quack/) — Roman Nozdrin.
* [MariaDB DuckDB: A New Playground for Analytics](https://mariadb.org/mariadb-duckdb-a-new-playground-for-analytics-a-first-look-at-the-new-storage-engine/) — Frédéric Descamps.
* [SHOW ENGINES](../../reference/sql-statements/administrative-sql-statements/show/show-engines.md)
* [CREATE TABLE](../../reference/sql-statements/data-definition/create/create-table.md)

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
